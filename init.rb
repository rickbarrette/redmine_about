#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

# Process start time, for the About page's uptime. init.rb isn't reloaded in development, so this stays put.
REDMINE_ABOUT_BOOTED_AT = Time.current unless defined?(REDMINE_ABOUT_BOOTED_AT)

Redmine::Plugin.register :redmine_about do
  name 'Redmine About plugin'
  author 'Rick Barrette'
  description "An admin About page: the image's version, build, run time and change log; a What's new dialog after each update"
  version '2026.12.2'
  url 'https://github.com/rickbarrette/redmine_about'
  author_url 'https://barrettefabrication.com'
  requires_redmine version_or_higher: '7.0.0'

  settings default: { 'whats_new' => '1' }, partial: 'settings/redmine_about'

  menu :admin_menu, :redmine_about, { controller: 'redmine_about', action: 'show' },
       caption: :label_redmine_about, icon: 'help', html: { class: 'icon' }, last: true
end

RedmineAbout::Hooks
