# Create User ID

An Alfred workflow that generates a random user ID, optionally prefixed with a
string you type.

```
uid            ->  k3j9x0m2qp7w
uid cust       ->  cust--k3j9x0m2qp7w
uid my_app     ->  my-app--k3j9x0m2qp7w
```

Press **Enter** to copy the ID to the clipboard and paste it into the app you
were using. **⌘L** shows it in Large Type.

## Install

You need macOS and Alfred with the Powerpack, because workflows are a Powerpack
feature. Nothing else is required: the workflow is plain zsh, which ships with
macOS.

1. Clone the repo and build the workflow file:

   ```sh
   git clone git@github.com:penguinistakc/create-user-id.git
   cd create-user-id
   ./build.sh
   ```

2. Double-click `Create-User-ID.alfredworkflow` and click **Import** in Alfred.

3. The first time you press Enter, macOS asks you to give Alfred Accessibility
   access (System Settings → Privacy & Security → Accessibility). Alfred needs it
   to paste into other apps. Without it, the ID is still copied to the clipboard.

To update, pull the latest changes, run `./build.sh` again and double-click the
new file. Alfred replaces the installed version.

To change the keyword from `uid`, open Alfred Preferences → Workflows →
Create User ID and double-click the Script Filter.

## How IDs are built

- The random part is 12 characters from
  `0123456789abcdefghjkmnpqrstvwxyz` (lowercase Crockford-style base32, which
  leaves out `i`, `l`, `o` and `u` to avoid look-alikes). It is read from
  `/dev/urandom`, the kernel's cryptographically secure random source, and every
  character is equally likely.
- If you type a string, it becomes the prefix, joined to the random part with
  `--`. Surrounding whitespace is trimmed, control characters are dropped,
  underscores become dashes and trailing dashes are removed, so `uid my_`
  gives `my--k3j9x0m2qp7w`.
- With no string, you get the bare random part.

## Development

| Path                         | Purpose                                         |
| ---------------------------- | ----------------------------------------------- |
| `workflow/generate_id.zsh`   | Script Filter that generates the ID as JSON     |
| `workflow/info.plist`        | Workflow definition: keyword → copy to clipboard |
| `build.sh`                   | Packages `workflow/` into `.alfredworkflow`     |
| `tests/test_generate_id.zsh` | Tests for prefix handling and JSON output       |

Run the tests:

```sh
./tests/test_generate_id.zsh
```
