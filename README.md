# apt

The apt repository of Pasteless, for Debian and systems that use Debian packages.
It is at `https://apt.pasteless.dev/`. The packages come from the releases of
[pasteless](https://github.com/pasteless-dev/pasteless). The decision is ADR 0034 in that
repository.

This repository has no program code. It has the script that builds the repository
(`build.sh`) and the workflow that signs it and publishes it (`.github/workflows/publish.yml`).

## Install

Run these commands once. They need `curl` and `sudo`.

```
sudo curl -fsSL https://apt.pasteless.dev/pasteless.asc -o /usr/share/keyrings/pasteless.asc
sudo tee /etc/apt/sources.list.d/pasteless.sources <<'EOT'
Types: deb
URIs: https://apt.pasteless.dev/
Suites: ./
Signed-By: /usr/share/keyrings/pasteless.asc
EOT
sudo apt update
sudo apt install pasteless
```

Later, `sudo apt update && sudo apt upgrade` gives you the new versions. The package
installs `pasteless` and `couldyou`, and it needs `bubblewrap`. The package is a
pre-release: its terms are in `/usr/share/doc/pasteless/copyright`.

When the signing key expires, `apt update` says that the signature is not valid. Then
download `pasteless.asc` again with the first command.

## Publish a release (for the maintainer)

1. In `pasteless`, push a tag `vX.Y.Z`. The workflow of that repository makes the release.
2. Here, open Actions, choose "Publish", and run the workflow.
3. Approve the run. It waits for the approval, because it uses the signing key.

The site has the `.deb` files of all the releases. The script checks each one against
`SHA256SUMS` before it builds the index.

## Set up (once)

1. **Make the key.** Use a key for this purpose only. It has no passphrase, because it is a
   secret of the workflow. It expires after two years:
   ```
   gpg --batch --passphrase '' --quick-generate-key 'Pasteless apt <admin@pasteless.dev>' ed25519 sign 2y
   gpg --armor --export-secret-keys FINGERPRINT
   ```
   Keep a copy of the secret key in a safe place, outside this repository.
2. **Make the environment.** In Settings, Environments, make `signing`. Add yourself as a required
   reviewer. Add the secret `GPG_PRIVATE_KEY` to it, with the output of the second command.
3. **Make a token for the releases** (while `pasteless` is private). In your GitHub settings, Developer
   settings, make a fine-grained token. The owner is `pasteless-dev`, the only repository is
   `pasteless`, and the only permission is "Contents: read-only". Add it to the environment
   `signing` as the secret `RELEASES_TOKEN`. When `pasteless` is public, delete the secret and the
   line `GH_TOKEN` in the workflow, and use `github.token`.
4. **Turn on Pages.** In Settings, Pages, set the source to "GitHub Actions". Set the custom
   domain to `apt.pasteless.dev`, and turn on "Enforce HTTPS".
5. **Add the DNS record.** `apt.pasteless.dev` is a `CNAME` to `pasteless-dev.github.io`.
6. **Run the workflow** as in "Publish a release".
