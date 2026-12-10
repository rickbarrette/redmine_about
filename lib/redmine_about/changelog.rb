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
  # The image's CHANGELOG.md, split into releases at each "## " heading, newest first as written.
  # A heading starts with the version ("## 2026.12.0 - 2026-12-10", "## [2026.12.0]") or "## Unreleased".
  class Changelog
    Release = Struct.new(:version, :date, :markdown, keyword_init: true) do
      def unreleased? = version.casecmp?('unreleased')
    end

    attr_reader :releases

    def self.load(dir = RedmineAbout.info_dir)
      path = Pathname(dir).join('CHANGELOG.md')
      parse(path.file? ? path.read : '')
    end

    def self.parse(text)
      releases = []
      current = nil
      in_fence = false
      text.to_s.each_line do |line|
        in_fence = !in_fence if line.start_with?('```', '~~~')
        if !in_fence && (heading = line[/\A## +(.+)/, 1])
          version = heading[/\A\[?([^\]\s]+)/, 1]
          current = { version: version, date: heading[/\d{4}-\d{2}-\d{2}/], lines: [] }
          releases << current
        elsif current
          current[:lines] << line
        end
      end
      new(releases.map { |r| Release.new(version: r[:version], date: r[:date], markdown: r[:lines].join.strip) })
    end

    def initialize(releases)
      @releases = releases
    end

    def empty? = releases.empty?

    # The release a running version belongs to. Dev builds are "<last release>-dev" and show the
    # Unreleased section (what's coming), or their release's notes when there's nothing unreleased.
    def release_for(version)
      version = version.to_s
      base = version.delete_suffix('-dev')
      exact = releases.find { |r| r.version == base }
      base == version ? exact : (releases.find(&:unreleased?) || exact)
    end
  end
end
