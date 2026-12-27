#!/bin/bash
# Godot 4.8 Android template references mipmap/themed_icon in resources.arsc
# but does not ship res/mipmap-anydpi-v26/themed_icon.xml, which can break
# install/launch on some devices (Samsung). This adds the file (copy of the
# adaptive icon), realigns (16K pages) and re-signs with the debug keystore.
# Usage: fix_apk_themed_icon.sh <raw.apk> <out.apk>
set -e
BT=$HOME/workspace/controle-de-viagens-apk/tools/android-sdk/build-tools/36.1.0
export JAVA_HOME=$HOME/workspace/controle-de-viagens-apk/tools/jdk17
export PATH=$JAVA_HOME/bin:$PATH
TMP=$(mktemp -d)
mkdir -p $TMP/res/mipmap-anydpi-v26
unzip -q "$1" "res/mipmap-anydpi-v26/icon.xml" -d $TMP
cp $TMP/res/mipmap-anydpi-v26/icon.xml $TMP/res/mipmap-anydpi-v26/themed_icon.xml
cp "$1" $TMP/unsigned.apk
(cd $TMP && zip -q unsigned.apk res/mipmap-anydpi-v26/themed_icon.xml)
$BT/zipalign -f -P 16 4 $TMP/unsigned.apk $TMP/aligned.apk
$BT/apksigner sign --ks $HOME/workspace/etheria/tools/android/debug.keystore \
  --ks-pass pass:android --ks-key-alias androiddebugkey --key-pass pass:android \
  --out "$2" $TMP/aligned.apk
$BT/apksigner verify "$2"
$BT/aapt2 dump badging "$2" > /dev/null
echo "OK: $2"
