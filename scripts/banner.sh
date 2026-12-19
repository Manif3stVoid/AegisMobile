#!/usr/bin/env bash
# Welcome banner shown when the container starts interactively.
cat <<'BANNER'
    _              _     __  __       _     _ _
   / \   ___  __ _(_)___|  \/  | ___ | |__ (_) | ___
  / _ \ / _ \/ _` | / __| |\/| |/ _ \| '_ \| | |/ _ \
 / ___ \  __/ (_| | \__ \ |  | | (_) | |_) | | |  __/
/_/   \_\___|\__, |_|___/_|  |_|\___/|_.__/|_|_|\___|
             |___/
   AegisMobile — Android + iOS Mobile App Pentest Environment
   ---------------------------------------------------------------
   workspace : /workspace        (mount your APKs / IPAs here)
   frida-srv : /opt/frida-server (push to device)
   ios-device: /opt/ios-device   (fsmon, dumpdecrypted, keychain)
   updates   : run  check-updates   to see outdated tools
   mobsf     : run  mobsf 0.0.0.0:8000   then open :8000
BANNER
exec /bin/bash
