#!/usr/bin/env bash
# Welcome banner shown when the container starts interactively.
cat <<'BANNER'
  __  __       _     _ _        ____            _            _
 |  \/  | ___ | |__ (_) | ___  |  _ \ ___ _ __ | |_ ___  ___| |_
 | |\/| |/ _ \| '_ \| | |/ _ \ | |_) / _ \ '_ \| __/ _ \/ __| __|
 | |  | | (_) | |_) | | |  __/ |  __/  __/ | | | ||  __/\__ \ |_
 |_|  |_|\___/|_.__/|_|_|\___| |_|   \___|_| |_|\__\___||___/\__|

   Android + iOS Mobile Application Pentest Environment
   ---------------------------------------------------------------
   workspace : /workspace        (mount your APKs / IPAs here)
   frida-srv : /opt/frida-server (push to device)
   ios-device: /opt/ios-device   (fsmon, dumpdecrypted, keychain)
   updates   : run  check-updates   to see outdated tools
   mobsf     : run  mobsf 0.0.0.0:8000   then open :8000
BANNER
exec /bin/bash
