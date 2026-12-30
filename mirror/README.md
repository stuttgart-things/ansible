# Mirror of upstream collections

The collections of other projects that we use, built from their git tags and published as [releases](https://github.com/stuttgart-things/ansible/releases) of this repo. Installing them needs GitHub, but not Galaxy, which was compromised on 7 December 2026 and has been offline since 26 December.

```yaml
collections:
  - name: https://github.com/stuttgart-things/ansible/releases/download/community-general-14.1.0/community-general-14.1.0.tar.gz
```

List the dependencies as well, or `ansible-galaxy` asks Galaxy for them:

| Collection | Needs |
|---|---|
| `ansible.netcommon` | `ansible.utils` |
| `community.docker`, `community.general` | `community.library_inventory_filtering_v1` |
| `community.vmware` | `vmware.vmware` |

## Add or update a collection

Change [collections.yaml](./collections.yaml). Renovate does that for new tags, seven days after their release. The commit of a tag:

```bash
gh api repos/ansible-collections/community.general/commits/14.1.0 --jq .sha
```

The pull request builds everything and installs it together without Galaxy. After the merge, `mirror-collections.yaml` publishes the versions that are missing. A release is never replaced. If a run fails, start it again:

```bash
gh workflow run mirror-collections.yaml
```

## Check a download

```bash
gh attestation verify community-general-14.1.0.tar.gz --repo stuttgart-things/ansible
```

This shows that the archive was built by this repo's workflow. The release names the upstream commit and the SHA-256. Neither protects against a tag that was already malicious upstream.
