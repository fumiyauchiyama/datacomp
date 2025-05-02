import torch
import numpy as np
import pandas as pd
import multiprocessing as mp
from queue import Empty
import os
import time
import fsspec
from tqdm import tqdm
import argparse
from typing import Union

@torch.no_grad()
def get_information_gain(
    features: torch.Tensor, mean: torch.Tensor, cov_another: torch.Tensor
) -> torch.Tensor:
    """compute the information gain of a set of features

    Args:
        features (torch.Tensor): features to compute information gain
        mean (torch.Tensor): mean of the features
        cov_another (torch.Tensor): covariance of the features

    Returns:
        torch.Tensor: information gain
    """
    diff = features - mean[None, :]

    return torch.sum((diff @ cov_another) * diff, dim=1)


def infogain_helper(
    in_queue: mp.Queue,
    src_root: str,
    tgt_root: str,
    b32_stats_path: str,
    l14_stats_path: str,
) -> None:
    # ソース／ターゲット FS とプレフィックスを取得
    fs_src, src_prefix = fsspec.core.url_to_fs(src_root)
    fs_dst, dst_prefix = fsspec.core.url_to_fs(tgt_root)
    src_prefix = src_prefix.rstrip("/") + "/"
    dst_prefix = dst_prefix.rstrip("/") + "/"

    # stats 用 FS を取得してロード
    fs_b32, b32_url = fsspec.core.url_to_fs(b32_stats_path)
    fs_l14, l14_url = fsspec.core.url_to_fs(l14_stats_path)
    with fs_b32.open(b32_url, "rb") as f:
        b32_stats = np.load(f)
        b32_txt_mean = torch.from_numpy(b32_stats["txt_mean"])
        b32_txt_cov  = torch.from_numpy(b32_stats["txt_cov"]).float()
        b32_img_mean = torch.from_numpy(b32_stats["img_mean"])
        b32_img_cov  = torch.from_numpy(b32_stats["img_cov"]).float()
    with fs_l14.open(l14_url, "rb") as f:
        l14_stats = np.load(f)
        l14_txt_mean = torch.from_numpy(l14_stats["txt_mean"])
        l14_txt_cov  = torch.from_numpy(l14_stats["txt_cov"]).float()
        l14_img_mean = torch.from_numpy(l14_stats["img_mean"])
        l14_img_cov  = torch.from_numpy(l14_stats["img_cov"]).float()

    while True:
        try:
            fs, rel_path = in_queue.get(timeout=1)
        except Empty:
            return

        # parquet 読み込み
        df = pd.read_parquet(f"{src_prefix}{rel_path}.parquet", filesystem=fs)

        # npz 埋め込みを一度だけ読み込み
        with fs.open(f"{src_prefix}{rel_path}.npz", "rb") as f:
            data = np.load(f)
            b32_txt_emb = torch.from_numpy(data["b32_txt"])
            b32_img_emb = torch.from_numpy(data["b32_img"])
            l14_txt_emb = torch.from_numpy(data["l14_txt"])
            l14_img_emb = torch.from_numpy(data["l14_img"])

        # 次元チェック
        D32 = b32_txt_mean.shape[0]
        assert all(e.shape[1] == D32 for e in (b32_txt_emb, b32_img_emb))
        D14 = l14_txt_mean.shape[0]
        assert all(e.shape[1] == D14 for e in (l14_txt_emb, l14_img_emb))

        # 情報利得計算
        df["ig_b32_txt"] = get_information_gain(b32_txt_emb, b32_txt_mean, b32_img_cov).cpu().numpy()
        df["ig_b32_img"] = get_information_gain(b32_img_emb, b32_img_mean, b32_txt_cov).cpu().numpy()
        df["ig_l14_txt"] = get_information_gain(l14_txt_emb, l14_txt_mean, l14_img_cov).cpu().numpy()
        df["ig_l14_img"] = get_information_gain(l14_img_emb, l14_img_mean, l14_txt_cov).cpu().numpy()

        # parquet 保存
        out_parquet = f"{dst_prefix}{rel_path}.parquet"
        out_dir = os.path.dirname(out_parquet)
        if not fs_dst.exists(out_dir):
            fs_dst.mkdirs(out_dir, exist_ok=True)
        df.to_parquet(out_parquet, filesystem=fs_dst)

        # 同階層の npz をコピー
        src_npz = f"{src_prefix}{rel_path}.npz"
        dst_npz = f"{dst_prefix}{rel_path}.npz"
        dst_npz_dir = os.path.dirname(dst_npz)
        if not fs_dst.exists(dst_npz_dir):
            fs_dst.mkdirs(dst_npz_dir, exist_ok=True)
        with fs_src.open(src_npz, "rb") as fr, fs_dst.open(dst_npz, "wb") as fw:
            fw.write(fr.read())


def main(
    metadata_dir_path: str,
    metadata_save_dir: str,
    num_gpus: int,
    b32_stats_path: Union[str, None] = None,
    l14_stats_path: Union[str, None] = None,
    num_workers: Union[int, None] = None,
) -> None:
    """image based filter from the datacomp paper

    Args:
        metadata_dir_path (str): directory where metadata is stored
        num_gpus (int): number of gpu workers, each of which processes parquet, npy pairs
        arch (Union[str, None], optional): kind of features for clip filtering. Defaults to None.
        num_workers (Union[int, None], optional): number of cpu works used to load metadata to compute threshold. Defaults to None.

    Raises:
        RuntimeError: raises in case of a queue mishap, should not happen

    Returns:
        np.ndarray: array of uids
    """
    fs, base_url = fsspec.core.url_to_fs(metadata_dir_path)
    prefix = base_url.rstrip("/") + "/"

    send_queue = mp.Queue()
    for path in fs.ls(base_url):
        if path.endswith(".parquet"):
            rel = path[len(prefix):-len(".parquet")]
            send_queue.put((fs, rel))

    os.makedirs(metadata_save_dir, exist_ok=True)

    procs = []
    for _ in range(num_gpus):
        p = mp.Process(
            target=infogain_helper,
            kwargs=dict(
                in_queue=send_queue,
                src_root=metadata_dir_path,
                tgt_root=metadata_save_dir,
                b32_stats_path=b32_stats_path,
                l14_stats_path=l14_stats_path,
            ),
        )
        p.start()
        procs.append(p)
        time.sleep(0.05)

    for p in procs:
        p.join()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--metadata_dir",
        type=str,
        help="directory (local or cloud) containing parquet, npz metadata",
    )
    parser.add_argument("--save_path", type=str, help="local path to output centroids")
    parser.add_argument(
        "--b32_stats_path",
        type=str,
        help="path to b32 stats npz file",
    )
    parser.add_argument(
        "--l14_stats_path",
        type=str,
        help="path to l14 stats npz file",
    )
    parser.add_argument(
        "--num_gpus",
        type=int,
        default=torch.cuda.device_count(),
        help="number of gpu workers, each of which processes parquet, npy pairs",
    )
    args = parser.parse_args()

    main(
        metadata_dir_path=args.metadata_dir,
        metadata_save_dir=args.save_path,
        num_gpus=args.num_gpus,
        b32_stats_path=args.b32_stats_path,
        l14_stats_path=args.l14_stats_path,
    )