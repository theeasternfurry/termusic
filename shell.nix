{
  pkgs ? import <nixpkgs> { },
}:

# Dev shell for termusic, mirroring the build inputs of the nixpkgs derivation.
#
# Build:  cargo build --features "rusty-libopus all-backends cover"
# Test:   cargo nextest run --features "rusty-libopus all-backends cover"
pkgs.mkShell {
  nativeBuildInputs = with pkgs; [
    pkg-config
    protobuf
    cmake
    rustPlatform.bindgenHook # sets LIBCLANG_PATH / BINDGEN_EXTRA_CLANG_ARGS

    # toolchain
    cargo
    rustc
    rustfmt
    clippy
    rust-analyzer
    cargo-nextest
  ];

  buildInputs =
    with pkgs;
    [
      dbus
      glib
      openssl
      sqlite
      libopus
      mpv-unwrapped
      clippy

      # gstreamer backend (plugins are needed at runtime to actually decode)
      gst_all_1.gstreamer
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-bad
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      alsa-lib
    ];

  RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";

  # runtime libs for `cargo run` (mpv / alsa / dbus are loaded outside of nix's rpath handling)
  LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath (
    with pkgs;
    [
      mpv-unwrapped
      alsa-lib
      dbus
      libopus
    ]
  );

  # let the gstreamer backend find its plugins
  GST_PLUGIN_SYSTEM_PATH_1_0 = pkgs.lib.makeSearchPath "lib/gstreamer-1.0" (
    with pkgs.gst_all_1;
    [
      gstreamer
      gst-plugins-base
      gst-plugins-good
      gst-plugins-bad
    ]
  );
}
