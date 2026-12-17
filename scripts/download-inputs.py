#!/usr/bin/env python3
"""Download and verify the Ubuntu Base and Sailfish SDK emulator inputs."""

import concurrent.futures
import hashlib
import json
import os
from pathlib import Path
import urllib.request


WORK = Path(os.environ.get("SFOS_WORK", "/home/bird/data/tmp/sfos-live"))
DOWNLOADS = WORK / "downloads"
USER_AGENT = "sfos-ubuntu-live-builder"
RELEASE_CONFIG = json.loads((Path(__file__).resolve().parents[1] / "config/release.json").read_text())
RELEASE = RELEASE_CONFIG["version"]
SDK_SEED_RELEASE = RELEASE_CONFIG["sdk_seed_version"]


def request(url):
    return urllib.request.urlopen(
        urllib.request.Request(url, headers={"User-Agent": USER_AGENT}),
        timeout=120,
    )


def download(url, target, digest):
    if target.exists():
        checksum = hashlib.sha256()
        with target.open("rb") as existing:
            while chunk := existing.read(1024 * 1024):
                checksum.update(chunk)
        if checksum.hexdigest() == digest:
            print(f"Already verified {target.name}", flush=True)
            return
    temporary = target.with_suffix(target.suffix + ".part")
    checksum = hashlib.sha256()
    count = 0
    with request(url) as response, temporary.open("wb") as output:
        while chunk := response.read(1024 * 1024):
            output.write(chunk)
            checksum.update(chunk)
            count += len(chunk)
    if checksum.hexdigest() != digest:
        raise RuntimeError(f"Checksum mismatch for {target.name}")
    temporary.replace(target)
    print(f"Verified {target.name}, {count // (1024 * 1024)} MiB", flush=True)


def ubuntu():
    base = "https://cdimage.ubuntu.com/ubuntu-base/releases/24.04/release/"
    filename = "ubuntu-base-24.04.5-base-amd64.tar.gz"
    digest = "e77b6f10c2590cef872b33ee9f635a0e3fd1f57fb074c0e52b5c7f56147a0c86"
    download(base + filename, DOWNLOADS / filename, digest)
    return {"filename": filename, "sha256": digest, "url": base + filename}


def sailfish():
    if SDK_SEED_RELEASE != "5.1.0.11":
        raise RuntimeError("No pinned SDK checksum for " + SDK_SEED_RELEASE)
    filename = f"Sailfish_OS-{SDK_SEED_RELEASE}-Sailfish_SDK_Emulator.7z"
    url = "https://releases.sailfishos.org/sdk/emulators/" + filename
    digest = "a92e06d3bac500495e9c49b4ed77dd07a826793a8e460725022851e8f4479a94"
    download(url, DOWNLOADS / filename, digest)
    return {"filename": filename, "sha256": digest, "url": url}


def surface_touch():
    base = "https://pkg.surfacelinux.com/debian/pool/main/"
    packages = {
        "l/linux-upstream/linux-image-7.3.6-1-surface_7.3.6-1_amd64.deb":
            "a5c110196db8a363a4843cac464d2ed6d3f37ed23fb5c3d6f7687a1a7e7049da",
        "i/iptsd/iptsd_3.1.1-1_amd64.deb":
            "51d1049b9a56e651fc9b3ca0f4c1cd5bc75c5194df636cf366a121cf2c8bbfe4",
    }
    inputs = []
    for path, digest in packages.items():
        filename = "iptsd.deb" if path.startswith("i/") else "surface-kernel.deb"
        download(base + path, DOWNLOADS / filename, digest)
        inputs.append({"filename": filename, "sha256": digest, "url": base + path})
    return inputs


def weston_compatibility():
    base = "https://archive.ubuntu.com/ubuntu/pool/universe/w/weston/"
    packages = [
        ("weston_9.0.0-4ubuntu1_amd64.deb", "f6abfdd55c0bdb62097e14cea2d4834ba4546f28210a68aa31c8cd9bab4e6969"),
        ("libweston-9-0_9.0.0-4ubuntu1_amd64.deb", "a54f399cb3b9f28314945875e40072eeb766a1fe0022659b66e88de43fa9c012"),
    ]
    inputs = []
    for filename, digest in packages:
        download(base + filename, DOWNLOADS / filename, digest)
        inputs.append({"filename": filename, "sha256": digest, "url": base + filename})
    return inputs


def sailfish_package_manager():
    packages = [
        ("augeas-libs-1.14.1+git1-1.7.3.jolla.i486.rpm", "7d41b31f50155665cd012b76217c8fb20b5bc17f29a0390f8e75d3206db3862f"),
        ("readline-8.3+git2-1.7.3.jolla.i486.rpm", "364d571d622f8e5a6b90d0c37bcb17416f43bad10c4fa9fccf6df3c6e1e4594b"),
        ("zypper-1.14.68+git1-1.7.4.jolla.i486.rpm", "e3d0f868e337b88a7b00736b2136c18c2c10937274105ce68cb3418215391570"),
    ]
    directory = DOWNLOADS / "sailfish-package-manager" / RELEASE
    directory.mkdir(parents=True, exist_ok=True)
    inputs = []
    for filename, digest in packages:
        url = f"https://releases.jolla.com/releases/{RELEASE}/jolla/i486/oss/i486/{filename}"
        download(url, directory / filename, digest)
        inputs.append({"filename": str((directory / filename).relative_to(DOWNLOADS)), "sha256": digest, "url": url})
    return inputs


def chum_gui():
    filename = "sailfishos-chum-gui-0.6.12-1.13.1.bso.i486.rpm"
    url = "https://repo.sailfishos.org/obs/sailfishos:/chum/5.1_i486/i486/" + filename
    digest = "417a1eb2d39ea09a9df30ab1a73ac0ed3142a4213f55c55c155437f2968c48cb"
    download(url, DOWNLOADS / filename, digest)
    return {"filename": filename, "sha256": digest, "url": url}


def sailfish_apps():
    packages = [
        ("ffmpeg-tools-5.1.10+git1-1.14.1.jolla.i486.rpm", "549ea13a1bb415b7607b36afebcfddf85820e192eba29cd25517325e101bc6e3"),
        ("mpris-qt5-1.0.6-1.4.10.jolla.i486.rpm", "4785ec75aedb5be179c574b69974d59e3cbed9bbdf3f87bcdc507cf866ee828a"),
        ("mpris-qt5-qml-plugin-1.0.6-1.4.10.jolla.i486.rpm", "7ffd9983a27a81c71294874d0047bb99ab100b3e287da02e649ff939f2c35b9e"),
    ]
    directory = DOWNLOADS / "sailfish-apps"
    directory.mkdir(parents=True, exist_ok=True)
    inputs = []
    for filename, digest in packages:
        url = f"https://releases.jolla.com/releases/{RELEASE}/jolla/i486/oss/i486/{filename}"
        download(url, directory / filename, digest)
        inputs.append({"filename": str((directory / filename).relative_to(DOWNLOADS)), "sha256": digest, "url": url})
    return inputs


def opencode():
    filename = "opencode-v2.5.1-linux-x86_64.xz"
    url = (
        "https://github.com/gmicroul/sailfish-x86-livecd/releases/download/"
        "gpd-pocket1-assets-v1/" + filename
    )
    digest = "5379ec8a39dd3b4958203dc5d6a61ba11a8ed825840063bdcad6cae88cae3c1d"
    download(url, DOWNLOADS / filename, digest)
    return {"filename": filename, "sha256": digest, "url": url}


def main():
    DOWNLOADS.mkdir(parents=True, exist_ok=True)
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        ubuntu_task = pool.submit(ubuntu)
        sailfish_task = pool.submit(sailfish)
        weston_task = pool.submit(weston_compatibility)
        package_manager_task = pool.submit(sailfish_package_manager)
        chum_task = pool.submit(chum_gui)
        touch_task = pool.submit(surface_touch)
        apps_task = pool.submit(sailfish_apps)
        opencode_task = pool.submit(opencode)
        inputs = {
            "sailfish_release": RELEASE,
            "sailfish_seed_release": SDK_SEED_RELEASE,
            "ubuntu": ubuntu_task.result(),
            "sailfish": sailfish_task.result(),
            "weston_compatibility": weston_task.result(),
            "sailfish_package_manager": package_manager_task.result(),
            "chum_gui": chum_task.result(),
            "surface_touch": touch_task.result(),
            "sailfish_apps": apps_task.result(),
            "opencode": opencode_task.result(),
        }
    (DOWNLOADS / "inputs.json").write_text(json.dumps(inputs, indent=2) + "\n")
    print(json.dumps(inputs, indent=2), flush=True)


if __name__ == "__main__":
    main()
