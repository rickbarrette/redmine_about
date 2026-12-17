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
  # they open after the image changes. A user made after the running image was built (a new shop's
  # owner, a new hire) joined on this version: nothing in it is new to them, so the notes are
  # marked seen without the dialog, and they get it from the next update on.
  #
  # The user's preferences keep the version they last saw and a fingerprint of each list item in its
  # notes. When items are added to or changed in that same version later (a rebuilt release, a dev
  # build's growing Unreleased section), the dialog shows again with those items highlighted. Edits
  # that change no list item don't bring it back.
  module WhatsNew
    PREF = :redmine_about_seen

    # html: the notes rendered once; items: a fingerprint per top-level list item, in page order
    Notes = Struct.new(:version, :release, :html, :items, :built_at, keyword_init: true)
    # What one user gets: the notes and the fingerprints to highlight (none for a new version)
    Unseen = Struct.new(:notes, :highlight, keyword_init: true)

    module_function

    def enabled?
      (Setting.plugin_redmine_about || {})['whats_new'].to_s != '0'
    end

    # What this user hasn't seen yet, or nil
    def unseen_for(user)
      return unless enabled? && user&.logged? && !user.must_change_password?

      notes = current
      return unless notes

      seen = user.pref[PREF]
      unless seen.is_a?(Hash)
        return mark_seen(user, notes) && nil if joined_on_this_version?(user, notes)

        return Unseen.new(notes: notes, highlight: [])
      end
      return Unseen.new(notes: notes, highlight: []) unless seen['version'] == notes.version

      fresh = notes.items - Array(seen['items'])
      Unseen.new(notes: notes, highlight: fresh) if fresh.any?
    end

    # Made after the running image was built (unknown without a build time: they see the dialog)
    def joined_on_this_version?(user, notes)
      notes.built_at.present? && user.created_on.present? && user.created_on > notes.built_at
    end

    def mark_seen(user, notes)
      pref = user.pref
      pref[PREF] = { 'version' => notes.version, 'items' => notes.items.uniq }
      pref.save
    end

    # The notes' HTML with the given items marked: a class on the <li> and a badge in front of it
    def highlighted_html(notes, highlight, badge)
      return notes.html if highlight.empty?

      fragment = Nokogiri::HTML::DocumentFragment.parse(notes.html)
      list_items(fragment).each do |li|
        next unless highlight.include?(fingerprint(li))

        li['class'] = [li['class'], 'about-new'].compact.join(' ')
        span = Nokogiri::XML::Node.new('span', fragment.document)
        span['class'] = 'about-new-badge'
        span.content = badge
        li.prepend_child(span)
      end
      fragment.to_html.html_safe # rubocop:disable Rails/OutputSafety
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
      build = BuildInfo.load(dir)
      version = build.version
      release = version && Changelog.load(dir).release_for(version)
      return unless release&.markdown.present?

      html = RedmineAbout.markdown_html(release.markdown)
      items = list_items(Nokogiri::HTML::DocumentFragment.parse(html)).map { |li| fingerprint(li) }
      Notes.new(version: version, release: release, html: html, items: items, built_at: build.built_at)
    end

    # Top-level list items: each bullet under a heading. A changed sub-item changes its parent's text.
    def list_items(fragment)
      fragment.children.select { |n| %w[ul ol].include?(n.name) }.flat_map { |list| list.element_children.select { |n| n.name == 'li' } }
    end

    def fingerprint(li)
      Digest::SHA256.hexdigest(li.text.squish)[0, 12]
    end
  end
end
