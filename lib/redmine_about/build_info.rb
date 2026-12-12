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
  # What the image build recorded in build.json. Every field may be missing: images built by hand or
  # before this plugin have no file at all, and then present? is false.
  class BuildInfo
    Plugin = Struct.new(:name, :version, :revision, :url, keyword_init: true)

    attr_reader :version, :image, :image_url, :revision, :revision_url, :built_at, :channel, :redmine_base, :plugins

    def self.load(dir = RedmineAbout.info_dir)
      path = Pathname(dir).join('build.json')
      new(path.file? ? JSON.parse(path.read) : {})
    rescue JSON::ParserError => e
      Rails.logger.warn("[redmine_about] #{path}: #{e.message}")
      new({})
    end

    def initialize(data)
      data = data.is_a?(Hash) ? data : {}
      @present = data.any?
      @version = data['version'].presence
      @image = data['image'].presence
      @image_url = safe_url(data['image_url'])
      @revision = data['revision'].presence
      @revision_url = safe_url(data['revision_url'])
      @built_at = parse_time(data['built_at'])
      @channel = data['channel'].presence
      @redmine_base = data['redmine_base'].presence
      @plugins = Array(data['plugins']).filter_map do |p|
        next unless p.is_a?(Hash) && p['name'].present?

        Plugin.new(name: p['name'], version: p['version'].presence, revision: p['revision'].presence, url: safe_url(p['url']))
      end.index_by(&:name)
    end

    def present? = @present

    # The image's build id: its timestamped tag (repo:7.0.4-20261211-2151), which names exactly one
    # image. An image can't contain its own digest, so this is the closest thing to it.
    def image_tag = image&.split(':', 2)&.last

    def development? = channel == 'development'

    private

    def parse_time(value)
      Time.iso8601(value.to_s)
    rescue ArgumentError
      nil
    end

    # Links go on the page as-is, so only http(s)
    def safe_url(value)
      value.to_s.match?(%r{\Ahttps?://}) ? value.to_s : nil
    end
  end
end
