# Thingport's Unraid template

The Unraid Community Applications (CA) template for [Thingport](https://github.com/Thingport/Thingport), a self-hosted
library for 3D print models. It installs one container, which runs its own database.

CA reads the template from this repository, so changes to it are made here.

The template's address, which must stay the same:
`https://raw.githubusercontent.com/Thingport/unraid-templates/main/templates/thingport.xml`

## Versions

CA offers two choices when you install:

| Tag                | Updates                                                                  |
| ------------------ | ------------------------------------------------------------------------ |
| `1.10.1` (default) | None by itself: you change the tag in the container's settings to update |
| `1`                | Unraid offers each new 1.x version                                       |

Thingport 2 will need a change of tag with either choice.

## Already running Thingport with Compose?

Stay on your Compose stack. This template starts with a new, empty database, so it wouldn't show your existing library,
even though its default `storage` folder is the same one. The
[Unraid Compose guide](https://github.com/Thingport/Thingport/blob/main/docs/install/unraid/README.md) still applies.

If you want to try this app anyway, change its **Storage** path to a new folder first, so the two libraries stay apart.

## FlareSolverr

Optional: it gets imports past Cloudflare checks on some model sites. Install FlareSolverr from CA, then enter
`http://<server-ip>:8191/v1` in Thingport under **Administration → Connections → FlareSolverr**. Use the server's IP
address: container names don't resolve on Unraid's default bridge network.

## For maintainers

### After a Thingport release

1. Set the new version in `<Repository>` in `templates/thingport.xml` and in the table above. For a new major version,
   change the `<Branch>` tag and its description too.
2. Open a pull request. Its checks install the template with Unraid's own code, then test registering, signing in
   after a restart, and changing the tag.
3. Merge to `main`, the branch in the template's address above.

### Test on an Unraid server

The checks can't cover Unraid's own pages or its `/mnt/user` storage, so test those on a server before a big change.
Use a server without a Thingport install, or change both appdata paths first.

1. Copy `templates/thingport.xml` to `/boot/config/plugins/dockerMan/templates-user/my-Thingport.xml`.
2. **Docker → Add Container**, choose **Thingport** under Template, and apply.
3. Check the icon and the WebUI button, and register an account.
4. Restart the container and sign in again.
5. Change the tag to `1`, apply, and check that the account is still there.

The choice between the two tags only appears when installing through CA.

## Licence

The files in this repository are under the [MIT licence](LICENSE). Thingport itself has
[its own licence](https://github.com/Thingport/Thingport/blob/main/LICENSE), the AGPL-3.0.
