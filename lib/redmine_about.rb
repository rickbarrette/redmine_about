#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

module RedmineAbout
  # Where the image build puts build.json and CHANGELOG.md. build.sh in the image project writes them.
  def self.info_dir
    Pathname(ENV['REDMINE_ABOUT_DIR'].presence || Rails.root.join('config', 'image_info'))
  end

  # The change log is Markdown whatever the site's text formatting is. Redmine's CommonMark
  # formatter sanitizes its output.
  def self.markdown_html(text)
    Redmine::WikiFormatting.to_html('common_mark', text.to_s).html_safe # rubocop:disable Rails/OutputSafety
  end

  def self.booted_at
    defined?(REDMINE_ABOUT_BOOTED_AT) ? REDMINE_ABOUT_BOOTED_AT : Time.current
  end
end
