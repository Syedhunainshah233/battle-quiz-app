#!/usr/bin/env bash
# Runs inside the emulator step. Retries while adb says "device offline".
PKG=com.battlequiz.battle_quiz
mkdir -p t
for i in $(seq 1 30); do
  st=$(adb get-state 2>&1)
  [ "$st" = "device" ] && [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ] && break
  adb reconnect offline >/dev/null 2>&1; sleep 6
done
adb devices
adb logcat -c
for i in 1 2 3 4 5; do adb install -r t/app.apk && break; sleep 8; done
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 30
timeout 30 adb exec-out screencap -p > t/s1_start.png
(timeout 20 adb shell pidof $PKG || echo "NOT RUNNING after launch") > t/pid1.txt
adb shell input tap 540 1000; sleep 6
timeout 30 adb exec-out screencap -p > t/s2_tap_category.png
adb shell input keyevent KEYCODE_BACK; sleep 3
adb shell input tap 810 2250; sleep 5
timeout 30 adb exec-out screencap -p > t/s3_shop.png
adb shell input tap 270 2250; sleep 3
(timeout 20 adb shell pidof $PKG || echo "NOT RUNNING after manual taps") > t/pid2.txt
timeout 240 adb shell monkey -p $PKG --throttle 600 --ignore-timeouts --ignore-crashes -s 11 200 > t/monkey1.txt 2>&1
timeout 180 adb shell monkey -p $PKG --throttle 400 --ignore-timeouts --ignore-crashes -s 99 200 > t/monkey2.txt 2>&1
sleep 3
timeout 30 adb exec-out screencap -p > t/s4_after_monkey.png
(timeout 20 adb shell pidof $PKG || echo "NOT RUNNING after monkey") > t/pid3.txt
adb logcat -d > t/logcat_full.txt
exit 0
