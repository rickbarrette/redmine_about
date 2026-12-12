#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

require 'digest'

module RedmineAbout
  # The "What's new" dialog: each user sees the running version's change log once, on the first page
  # they open after the image changes (a new user, on their first page after signing in). What they
  # last saw is kept in their preferences, keyed on the version and the notes' text, so notes edited
  # in a rebuilt release, or a dev build's growing Unreleased section, show again.
  module WhatsNew
    PREF = :redmine_about_seen_notes

    Notes = Struct.new(:version, :release, :key, keyword_init: true)

    module_function

    def enabled?
      (Setting.plugin_redmine_about || {})['whats_new'].to_s != '0'
    end

    # The notes this user hasn't seen yet, or nil
    def unseen_for(user)
      return unless enabled? && user&.logged? && !user.must_change_password?

      notes = current
      notes if notes && user.pref[PREF] != notes.key
    end

    def mark_seen(user, notes)
      pref = user.pref
      pref[PREF] = notes.key
      pref.save
    end

    # The running version's notes, or nil without build info or a change log section for it.
    # Read again only when either file changes.
    def current(dir = RedmineAbout.info_dir)
      files = %w[build.json CHANGELOG.md].map { |f| Pathname(dir).join(f) }
      stamp = [dir.to_s, *files.map { |f| f.file? ? f.mtime.to_f : nil }]
      @cache = nil unless @cache && @cache[0] == stamp
      @cache ||= [stamp, load(dir)]
      @cache[1]
    end

    def load(dir)
      version = BuildInfo.load(dir).version
      release = version && Changelog.load(dir).release_for(version)
      return unless release&.markdown.present?

      Notes.new(version: version, release: release,
                key: "#{version}/#{Digest::SHA256.hexdigest(release.markdown)[0, 12]}")
    end
  end
end
