# Thingport's Unraid template

The Unraid Community Applications (CA) template for [Thingport](https://github.com/Thingport/Thingport), a self-hosted
library for 3D print models. It installs one container, which runs its own database.

CA reads the template from this repository, so changes to it are made here.

These addresses must stay the same, as CA and installed apps use them:

- `https://raw.githubusercontent.com/Thingport/unraid-templates/main/templates/thingport.xml`
- `https://raw.githubusercontent.com/Thingport/unraid-templates/main/icon.png`

## Versions

The template uses the tag `1`, the newest 1.x version of Thingport. Unraid offers each update, and you choose when to
install it. To stay on one version, set an exact tag in the container's settings, such as
`ghcr.io/thingport/thingport:1.10.1`.

Thingport 2 will need a change of tag.

## Already running Thingport with Compose?

Stay on your Compose stack. This template starts with a new, empty database, so it wouldn't show your existing library.
The [Unraid Compose guide](https://github.com/Thingport/Thingport/blob/main/docs/install/unraid/README.md) still applies.

Trying this app leaves that library alone: it keeps its own files in `/mnt/user/appdata/thingport-app`. Both use port
8580, so stop the stack first or give this app another port.

## FlareSolverr

Optional: it gets imports past Cloudflare checks on some model sites. Install FlareSolverr from CA, then enter
`http://<server-ip>:8191/v1` in Thingport under **Administration → Connections → FlareSolverr**. Use the server's IP
address: container names don't resolve on Unraid's default bridge network.

## For maintainers

### After a Thingport release

Nothing to do for a 1.x release: the tag `1` moves to it by itself, and this repository's checks try it every week.

For a new major version, change the tag in `<Repository>` in `templates/thingport.xml` and under Versions above, then
open a pull request. Its checks install the template with Unraid's own code, then test registering, signing in after a
restart, and updating from an older version.

### Test on an Unraid server

The checks can't cover Unraid's own pages or its `/mnt/user` storage, so test those on a server before a big change.
Use a server without this app. If Thingport runs there as a Compose stack, choose another port in step 2.

1. Copy `templates/thingport.xml` to `/boot/config/plugins/dockerMan/templates-user/my-Thingport.xml`.
2. **Docker → Add Container**, choose **Thingport** under Template, and apply.
3. Check the icon and the WebUI button, and register an account.
4. Restart the container and sign in again.

## Licence

The files in this repository are under the [MIT licence](LICENSE). Thingport itself has
[its own licence](https://github.com/Thingport/Thingport/blob/main/LICENSE), the AGPL-3.0.
