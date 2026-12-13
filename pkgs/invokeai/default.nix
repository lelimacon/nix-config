# InvokeAI (https://github.com/invoke-ai/InvokeAI) -- browser UI for local
# image generation and mask-based editing/inpainting.
#
# Why not a plain nixpkgs package: upstream pins `numpy<2` plus exact
# `onnx`/`onnxruntime`/`mediapipe` versions, which is incompatible with what
# nixpkgs' `torch` is built against -- `python3.withPackages` cannot express
# it. Nothing needs compiling though: the PyPI wheel already contains the
# prebuilt React frontend. The only work is resolving the pinned dependency
# set, so this wrapper lets `uv` do that into a per-user venv on first run.
{
  glib,
  lib,
  libGL,
  python312,
  rocmPackages,
  stdenv,
  uv,
  writeShellApplication,
  zlib,
}:
let
  version = "7.0.0";

  # ROCm build of torch, matching what invokeai resolves from PyPI. AMD GPUs
  # need this: the PyPI wheel is CUDA-only and silently falls back to CPU.
  rocmVersion = "7.14";

  # torch's bundled CUDA libs and opencv look these up the ELF way; a nix python
  # has no /usr/lib to find them in.
  runtimeLibs = lib.makeLibraryPath [
    stdenv.cc.cc
    glib
    libGL
    zlib
  ];
in
writeShellApplication
{
  name = "invokeai";

  runtimeInputs = [
    python312
    uv
  ] ++ lib.optional stdenv.hostPlatform.isLinux rocmPackages.rocminfo;

  text = ''
    # Holds models/, databases/ and outputs/. The venv sits next to them so a
    # version bump is a matter of deleting one directory.
    root="''${INVOKEAI_ROOT:-''${XDG_DATA_HOME:-$HOME/.local/share}/invokeai}"
    venv="$root/.venv"

    # Never let uv fetch an interpreter; we ship the one invokeai wants
    # (it requires >=3.12,<3.13).
    export UV_PYTHON_DOWNLOADS=never
    export LD_LIBRARY_PATH="${runtimeLibs}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

    mkdir -p "$root"

    # The PyPI torch is built for CUDA; on an AMD box it just silently runs on
    # CPU. /dev/kfd only exists when the amdgpu driver is loaded, so use it to
    # decide which torch flavour to swap in.
    accelerator="cu"
    if [ -e /dev/kfd ]; then
      accelerator="rocm${rocmVersion}"
    fi

    if [ ! -e "$venv/invokeai-${version}-$accelerator" ]; then
      echo "invokeai: first run, installing ${version} ($accelerator) into $venv" >&2
      echo "invokeai: this downloads several GB (torch), one time only" >&2
      rm -rf "$venv"
      uv venv --quiet --python "${python312.interpreter}" "$venv"
      uv pip install --quiet --python "$venv/bin/python" "invokeai==${version}"
      if [ "$accelerator" != cu ]; then
        uv pip install --quiet --python "$venv/bin/python" \
          --index-url "https://download.pytorch.org/whl/$accelerator" \
          --reinstall-package torch --reinstall-package torchvision \
          torch torchvision
      fi
      touch "$venv/invokeai-${version}-$accelerator"
    fi

    export INVOKEAI_ROOT="$root"
    exec "$venv/bin/invokeai-web" "$@"
  '';
}
