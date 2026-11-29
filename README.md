# TomoriLab Homebrew tap

Install containerdock on Apple silicon with macOS 26 or later and Xcode 26 or later:

```sh
brew install TomoriLab/tap/containerdock
container system start
containerdock doctor
containerdock init
containerdock start
docker ps
```

The formula builds development snapshot `0.1.0-20261129-1795922652` from source. The last component is the source commit’s Unix timestamp (UTC). It installs the
containerdock CLI and its nerdctl launcher. The guest nerdctl binary is installed
separately. This snapshot supports Apple container service 1.7.1.
