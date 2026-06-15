# Publishing the demo download

The landing site ([sliss/admaxxing-landing](https://github.com/sliss/admaxxing-landing))
links its **Download admaxxing.dmg** button to a file hosted on **Vercel Blob**,
not to a copy committed in either repo. To ship a new demo build you rebuild the
`.dmg` here and overwrite that one blob — the public URL never changes, so the
site needs no edits.

## Public download URL (stable)

```
https://s8k87examtfe29vq.public.blob.vercel-storage.com/admaxxing.dmg
```

Keep this constant by always uploading with `--pathname admaxxing.dmg --force true`.

## Where the file lives

- **Blob store:** `admaxxing-dl` (region `iad1`), connected to the Vercel project
  `admaxxing-landing`.
- **Write token:** `BLOB_READ_WRITE_TOKEN`. It is **not** stored in either git repo.
  Get it from one of:
  - the landing repo's gitignored `.env.local` (created by `vercel env pull`), or
  - Vercel dashboard → project `admaxxing-landing` → **Storage** → `admaxxing-dl`, or
  - `vercel env pull` after `vercel link --project admaxxing-landing`.

## Update steps

### Easiest: the publish script

[`scripts/publish-demo.sh`](scripts/publish-demo.sh) builds (optionally) and
uploads in one go, resolving the token from `$BLOB_READ_WRITE_TOKEN` or the
sibling landing repo's `.env.local`:

```bash
./scripts/publish-demo.sh           # upload the existing build/admaxxing.dmg
./scripts/publish-demo.sh --build   # rebuild with package.sh first, then upload
```

### Manual

From the root of this repo:

```bash
# 1. Build a fresh .app + .dmg into ./build
./scripts/package.sh

# 2. Overwrite the published blob (URL stays the same).
#    Provide the write token via the env var or --rw-token.
vercel blob put build/admaxxing.dmg \
  --pathname admaxxing.dmg \
  --force true \
  --rw-token "$BLOB_READ_WRITE_TOKEN"
```

`vercel blob put` prints the URL on success — it should match the stable URL above.

### Notes

- `--force true` is required to overwrite an existing blob; without it the upload
  fails because `admaxxing.dmg` already exists.
- The demo build is ad-hoc signed (not notarized), so users still run the one-time
  quarantine-clear after installing:

  ```bash
  xattr -dr com.apple.quarantine /Applications/admaxxing.app
  ```

  Ship a Developer ID–signed + notarized build (see the README's "Signed &
  notarized release" section) to drop that step.
- The landing site itself auto-deploys from `main` on Vercel; only the `.dmg`
  bytes live in Blob, so a new build needs **no** change or redeploy of the site.
