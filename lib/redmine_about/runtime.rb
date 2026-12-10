#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

require 'open3'
require 'socket'

module RedmineAbout
  # Facts about the running process, as [label, value] pairs for the page
  module Runtime
    module_function

    def pairs
      [
        [:label_redmine_about_redmine, Redmine::VERSION.to_s],
        [:label_redmine_about_ruby, "#{RUBY_VERSION}p#{RUBY_PATCHLEVEL} (#{RUBY_PLATFORM})"],
        [:label_redmine_about_rails, Rails.version],
        [:label_redmine_about_database, database],
        [:label_redmine_about_web_server, web_server],
        [:label_redmine_about_environment, Rails.env],
        [:label_redmine_about_host, Socket.gethostname],
        [:label_redmine_about_pandoc, pandoc]
      ]
    end

    def database
      conn = ActiveRecord::Base.connection
      version = conn.respond_to?(:database_version) ? conn.database_version : nil
      version = version.full_version_string if version.respond_to?(:full_version_string)
      [conn.adapter_name, version.presence].compact.join(' ')
    rescue StandardError
      ActiveRecord::Base.connection_db_config.adapter
    end

    def web_server
      defined?(Puma::Const::PUMA_VERSION) ? "Puma #{Puma::Const::PUMA_VERSION}" : nil
    end

    # Cached: the binary doesn't change while the process runs
    def pandoc
      return @pandoc if defined?(@pandoc)

      out, status = Open3.capture2e('pandoc', '--version')
      @pandoc = status.success? ? out.lines.first.to_s.sub(/\Apandoc\s*/, '').strip : nil
    rescue SystemCallError
      @pandoc = nil
    end
  end
end
