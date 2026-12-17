# Redmine About

An **Administration › About** page for a Redmine Docker image: the image's own version, build commit, build date, how long Redmine has been running, the plugins it runs, and the image's change log.

The page is for admins only. Every user gets a **What's new** dialog once after each update. It needs Redmine 7.

## What it shows

* **Version and build**: the image version (for example `2026.12.0`, or `2026.12.0-dev` for a development build), the build (the image's timestamped tag, such as `7.0.4-20261210-1405`, linked to its registry page: an image can't contain its own digest, so this unique, never-reused tag stands in for it), the commit it was built from (linked), when the image was built, when this process started, how long it's been running, and the Redmine base image.
* **What's new**: the change log section for the running version. Development builds show the `## Unreleased` section when it has notes. Earlier sections are folded underneath.
* **Runtime**: Redmine, Ruby, Rails, database, web server, environment, host and pandoc versions. For Redmine's own checks, follow the Information link.
* **Plugins**: each running plugin's version next to the commit the image was built from. A plugin running a different version than the image was built with (for example a development plugins folder) is highlighted.

## What's new dialog

The first page each signed-in user opens after the image changes shows the running version's change log section in a dialog, once. Users made after the running image was built (a new shop's owner, a new hire) skip that version's notes, since nothing in it is new to them; they get the dialog from the next update on. Admins also get a link to the full change log. It's left off the sign-in, password and two-factor pages, and off the About page itself.

Each user's preferences keep the version they last saw and a fingerprint of each list item in its notes. When items are added to or reworded in that same version later (a release rebuilt with more notes folded in, or a development build's growing `## Unreleased` section), the dialog shows again, scrolled to the first new item, with the new and changed items highlighted and marked **New**. A change to a sub-item marks its parent. Edits outside the lists don't bring the dialog back. Images without build information or without a change log section for their version show nothing.

Turn it off in **Administration › Plugins › Redmine About plugin › Configure**.

## Where the information comes from

The plugin keeps no data. The image build puts two files in `config/image_info/` (set `REDMINE_ABOUT_DIR` to use another folder):

`build.json`:

```json
{
  "version": "2026.12.0",
  "image": "you/redmine:7.0.4-20261210-1405",
  "image_url": "https://hub.docker.com/r/you/redmine/tags?name=7.0.4-20261210-1405",
  "revision": "abc1234",
  "revision_url": "https://git.example.com/you/redmine-image/commit/abc1234…",
  "built_at": "2026-12-10T14:05:00Z",
  "channel": "latest",
  "redmine_base": "7.0.4",
  "plugins": [
    {"name": "redmine_about", "version": "2026.12.0", "revision": "def5678", "url": "https://github.com/…/commit/def5678…"}
  ]
}
```

`channel` is `latest` (production) or `development`. Any field can be missing. Without the file the page says the image has no build information and still shows the runtime and plugins.

`CHANGELOG.md`: Markdown, one `## ` heading per release, newest first. A heading starts with the version: `## 2026.12.0 - 2026-12-10`, `## [2026.12.0]` or `## Unreleased`. Any other heading text works too (for example `## 2026-11 · November 2026`) and shows as an earlier section. The change log is always rendered as Markdown, whatever the site's text formatting is.

## Running the tests

```
bundle exec rake redmine:plugins:test NAME=redmine_about RAILS_ENV=test
```

## License

MIT
