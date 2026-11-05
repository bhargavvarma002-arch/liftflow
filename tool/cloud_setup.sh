#!/usr/bin/env bash
# Run with bash to install/refresh tools; source to activate retained tools only.
# The existing isolated checkout is used. Do not create a Git worktree.
liftflow_activate_cloud_tools() {
  export PATH="/workspace/tools/flutter/bin:$PATH"
  export PUB_CACHE=/workspace/.pub-cache CI=true
  export XDG_CONFIG_HOME=/workspace/.config
  export ANALYZER_STATE_LOCATION_OVERRIDE=/workspace/.analyzer
  export ANDROID_HOME=/workspace/tools/android-sdk
  export ANDROID_USER_HOME=/workspace/.android
  export GRADLE_USER_HOME=/workspace/.gradle
  export GRADLE_OPTS=-Dorg.gradle.workers.max=2
  export JAVA_HOME=/workspace/tools/jdk-21.0.13+9
  export JAVA_TOOL_OPTIONS
  JAVA_TOOL_OPTIONS="$(python - <<'PY'
import os,re,urllib.parse
options=['-Djava.util.prefs.userRoot=/workspace/.java-prefs',
         '-Djavax.net.ssl.trustStore=/etc/ssl/certs/java/cacerts']
proxy=urllib.parse.urlsplit(os.environ.get('HTTPS_PROXY',''))
if proxy.hostname:
    if proxy.username or proxy.password or not re.fullmatch(r'[A-Za-z0-9.-]+',proxy.hostname):
        raise SystemExit('Configure a supported proxy without placing credentials in Java options.')
    port=proxy.port or 8080
    for protocol in ('https','http'):
        options += [f'-D{protocol}.proxyHost={proxy.hostname}',f'-D{protocol}.proxyPort={port}']
print(' '.join(options))
PY
)"
}

if [[ -n "${BASH_SOURCE[0]:-}" && "${BASH_SOURCE[0]}" != "$0" ]]; then
  liftflow_activate_cloud_tools
  return
fi

set -euo pipefail
mkdir -p /workspace/tools /workspace/.android /workspace/.java-prefs
if [[ ! -d /workspace/tools/flutter/.git ]]; then
  git clone --depth 1 --branch 3.47.7 https://github.com/flutter/flutter.git /workspace/tools/flutter
fi
test "$(git -C /workspace/tools/flutter rev-parse HEAD)" = abaf9c523780a608bd46686fd5e53740a07077f8
python - <<'PY'
from pathlib import Path
import hashlib,tarfile,urllib.request,zipfile
root=Path('/workspace/tools')
if not (root/'jdk-21.0.13+9/bin/javac').exists():
    name='OpenJDK21U-jdk_x64_linux_hotspot_21.0.13_9.tar.gz'
    url='https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.13%2B9/'+name
    checksum=urllib.request.urlopen(url+'.sha256.txt',timeout=60).read().decode().split()[0]
    archive=root/name
    if not archive.exists(): urllib.request.urlretrieve(url,archive)
    if hashlib.sha256(archive.read_bytes()).hexdigest()!=checksum:
        raise SystemExit('JDK checksum verification failed')
    with tarfile.open(archive) as bundle: bundle.extractall(root,filter='data')
dest=root/'android-sdk/cmdline-tools/latest'
if not (dest/'bin/sdkmanager').exists():
    name='commandlinetools-linux-16111833_latest.zip'
    archive=root/'android-commandline.zip'
    if not archive.exists():
        urllib.request.urlretrieve('https://dl.google.com/android/repository/'+name,archive)
    # Checksum from Google's official Android repository XML for this artifact.
    if hashlib.sha1(archive.read_bytes()).hexdigest()!='e025545c62a8e64c7559119566a569fb1dec5f60':
        raise SystemExit('Android command-line tools checksum verification failed')
    with zipfile.ZipFile(archive) as bundle:
        for item in bundle.infolist():
            path=Path(item.filename)
            if not item.filename.startswith('cmdline-tools/') or item.is_dir(): continue
            target=dest/Path(*path.parts[1:])
            if not target.resolve().is_relative_to(dest.resolve()):
                raise SystemExit('Invalid Android archive path')
            target.parent.mkdir(parents=True,exist_ok=True)
            target.write_bytes(bundle.read(item))
            mode=(item.external_attr>>16)&0o777
            if mode: target.chmod(mode)
PY
liftflow_activate_cloud_tools
python - <<'PY'
import subprocess
sdk='/workspace/tools/android-sdk'
command=sdk+'/cmdline-tools/latest/bin/sdkmanager'
subprocess.run([command,'--sdk_root='+sdk,'--licenses'],input='y\n'*100,text=True,check=True)
subprocess.run([command,'--sdk_root='+sdk,'platforms;android-35','platforms;android-36',
               'build-tools;35.0.0','build-tools;36.0.0','platform-tools',
               'ndk;28.2.13676358','cmake;3.22.1'],input='y\n'*100,text=True,check=True)
PY
flutter --version
flutter precache --web --linux --android
cd /workspace/liftflow
flutter pub get --enforce-lockfile
