{
  runCommand,
  mesa,
  patchelf,
  removeReferencesTo,
}:

# Just Mesa's EGL, GBM and llvmpipe, with libLLVM copied in, so a CPU-rendered image skips its Vulkan drivers, Python and LLVM's static archives.
runCommand "mesa-swrast-${mesa.version}"
  {
    nativeBuildInputs = [
      patchelf
      removeReferencesTo
    ];
  }
  ''
    mkdir -p $out/lib/gbm $out/share/glvnd/egl_vendor.d
    cp -P ${mesa}/lib/libEGL_mesa.so* ${mesa}/lib/libgallium-*.so $out/lib/
    cp ${mesa}/lib/gbm/dri_gbm.so $out/lib/gbm/
    gallium=$(echo $out/lib/libgallium-*.so)
    llvm=$(patchelf --print-rpath $gallium | tr : '\n' | grep -- '-llvm-')
    cp $llvm/libLLVM.so.* $out/lib/
    chmod -R u+w $out/lib

    for f in $gallium $out/lib/libEGL_mesa.so.0.0.0 $out/lib/gbm/dri_gbm.so; do
      rpath=$(patchelf --print-rpath $f | tr : '\n' | grep -v -e '-llvm-' -e '-vulkan-loader-' -e '${mesa}' | tr '\n' :)
      patchelf --set-rpath "$out/lib:$rpath" $f
    done
    remove-references-to -t ${mesa} $out/lib/*.so* $out/lib/gbm/*.so

    sed 's|${mesa}|'$out'|' ${mesa}/share/glvnd/egl_vendor.d/50_mesa.json > $out/share/glvnd/egl_vendor.d/50_mesa.json
  ''
