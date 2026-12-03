# apt

Repository of Pasteless, for Debian and systems that use Debian packages.
It is at [apt.pasteless.dev](https://apt.pasteless.dev/). The packages
come from the releases of Pasteless.

This repository has no program code. It has the script that builds the
repository (`build.sh`) and the workflow that signs it and publishes it
(`.github/workflows/publish.yml`).

## Setup

Install the repository key

```
sudo curl -fsSL https://apt.pasteless.dev/pasteless.asc -o /usr/share/keyrings/pasteless.asc
gpg --show-keys --fingerprint /usr/share/keyrings/pasteless.asc
```

The fingerprint must be this one (if not, stop and delete the file)

```
4D3A 81DC 3AAB 7B86 04F7  2307 6F11 CD22 7778 6C71
```

Then set up apt and install

```
echo 'deb [signed-by=/usr/share/keyrings/pasteless.asc] https://apt.pasteless.dev/ ./' | sudo tee /etc/apt/sources.list.d/pasteless.list
sudo apt update
sudo apt install pasteless pasteless-keyring
```

The package `pasteless-keyring` is optional. It takes care of updating the
reporitory key fingerprint when it is renewed, reducing maintenance on
your end.
