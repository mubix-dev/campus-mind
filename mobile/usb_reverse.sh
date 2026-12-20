#!/usr/bin/env bash

ADB=$(command -v adb || echo "$HOME/Android/Sdk/platform-tools/adb")

devices=$("$ADB" devices | awk 'NR>1 && $2=="device" {print $1}')
if [ -z "$devices" ]; then
  echo "No device found. Plug in the phone (USB debugging on) or start the emulator."
  exit 1
fi

for device in $devices; do
  "$ADB" -s "$device" reverse tcp:8000 tcp:8000 && echo "OK  $device: localhost:8000 -> laptop:8000"
done
