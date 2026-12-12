#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

require File.expand_path('../test_helper', __dir__)

class WhatsNewTest < Redmine::IntegrationTest
  include RedmineAboutTestHelper
  fixtures :users, :email_addresses, :user_preferences, :projects, :members, :member_roles, :roles,
           :enabled_modules, :trackers, :projects_trackers

  def setup
    Setting.plugin_redmine_about = { 'whats_new' => '1' }
  end

  def test_shown_once_after_sign_in
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      log_user('jsmith', 'jsmith')
      get '/my/page'
      assert_response :success
      assert_select 'dialog#about-whats-new h3', text: /What's new in 2026.12.0/
      assert_select 'dialog#about-whats-new .wiki strong', text: 'release'
      assert_select 'dialog#about-whats-new a.about-whats-new-more', 0, 'only admins get the About link'

      get '/projects'
      assert_select 'dialog#about-whats-new', 0
    end
  end

  def test_shown_again_for_a_new_version_or_folded_in_items
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do |dir|
      log_user('jsmith', 'jsmith')
      get '/projects'
      assert_select 'dialog#about-whats-new'

      File.write(File.join(dir, 'build.json'), sample_build(version: '2026.12.1').to_json)
      bump_mtime(dir)
      get '/projects'
      assert_select 'dialog#about-whats-new h3', text: /2026.12.1/

      assert_select 'dialog#about-whats-new .about-whats-new-updated', 0
      assert_select 'dialog#about-whats-new li.about-new', 0

      File.write(File.join(dir, 'CHANGELOG.md'), SAMPLE_CHANGELOG.sub('- Second release', "- Second release\n- Folded in"))
      bump_mtime(dir)
      get '/projects'
      assert_select 'dialog#about-whats-new .about-whats-new-updated'
      assert_select 'dialog#about-whats-new li.about-new', count: 1, text: /Folded in/
      assert_select 'dialog#about-whats-new li.about-new .about-new-badge', text: 'New'

      get '/projects'
      assert_select 'dialog#about-whats-new', 0
    end
  end

  def test_admin_gets_a_link_to_the_about_page
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      log_user('admin', 'admin')
      get '/projects'
      assert_select 'dialog#about-whats-new a.about-whats-new-more[href=?]', '/admin/about'
    end
  end

  def test_not_shown_when_turned_off_or_without_notes
    Setting.plugin_redmine_about = { 'whats_new' => '0' }
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      log_user('jsmith', 'jsmith')
      get '/projects'
      assert_select 'dialog#about-whats-new', 0
    end

    Setting.plugin_redmine_about = { 'whats_new' => '1' }
    with_info_dir(build: sample_build(version: '2025.01.0'), changelog: SAMPLE_CHANGELOG) do
      get '/projects'
      assert_select 'dialog#about-whats-new', 0
    end
  end

  def test_not_shown_to_anonymous_users_or_on_the_sign_in_page
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      get '/projects'
      assert_select 'dialog#about-whats-new', 0
      get '/login'
      assert_select 'dialog#about-whats-new', 0
    end
  end

  private

  # The notes are cached on the files' mtimes, which can land in the same instant within a test
  def bump_mtime(dir)
    t = Time.now + rand(1000) + 1
    Dir[File.join(dir, '*')].each { |f| File.utime(t, t, f) }
  end
end
