#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

class RedmineAboutController < ApplicationController
  layout 'admin'
  self.main_menu = false
  menu_item :redmine_about

  before_action :require_admin

  def show
    @build = RedmineAbout::BuildInfo.load
    @changelog = RedmineAbout::Changelog.load
    @version = @build.version
    @current_release = @changelog.release_for(@version) if @version
    @older_releases = @changelog.releases - [@current_release]
    @booted_at = RedmineAbout.booted_at
    @runtime = RedmineAbout::Runtime.pairs
    @plugins = plugin_rows
  end

  private

  # Running plugins, plus any the image was built with that didn't load
  def plugin_rows
    running = Redmine::Plugin.all.index_by { |p| p.id.to_s }
    names = (running.keys + @build.plugins.keys).uniq.sort
    names.map do |name|
      plugin = running[name]
      built = @build.plugins[name]
      { id: name, name: plugin&.name || name, version: plugin&.version&.to_s, built: built,
        differs: plugin && built&.version && built.version != plugin.version.to_s }
    end
  end
end
