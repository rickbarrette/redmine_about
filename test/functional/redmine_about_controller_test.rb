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

class RedmineAboutControllerTest < Redmine::ControllerTest
  include RedmineAboutTestHelper
  fixtures :users, :email_addresses, :user_preferences

  def test_admin_sees_version_build_runtime_and_release_notes
    @request.session[:user_id] = 1
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      get :show
    end
    assert_response :success
    assert_select '.about-version-number', text: '2026.12.0'
    assert_select '.about-build', text: /Build\s+7.0.4-20261210-1405/
    assert_select 'a[href=?]', 'https://hub.docker.com/r/example/redmine/tags?name=7.0.4-20261210-1405'
    assert_select '.about-build', text: /Source\s+abc1234/
    assert_select 'a[href=?]', 'https://git.example.com/osor/redmine_docker/commit/abc1234', text: 'abc1234'
    assert_select '#whats-new h3', text: /What's new in 2026.12.0/
    assert_select '#whats-new .wiki strong', text: 'release'
    assert_select 'table.about-pairs td', text: Redmine::VERSION.to_s
    assert_select 'table.about-plugins td.name', text: 'Redmine About plugin'
    assert_select 'details.about-older summary strong', text: '2026.12.1'
    assert_select '#admin-menu a.redmine-about.selected'
  end

  def test_older_build_info_without_image_shows_commit_as_build
    @request.session[:user_id] = 1
    with_info_dir(build: sample_build(image: nil, image_url: nil)) do
      get :show
    end
    assert_select '.about-build', count: 1, text: /Build\s+abc1234/
  end

  def test_dev_build_shows_unreleased_notes
    @request.session[:user_id] = 1
    with_info_dir(build: sample_build(version: '2026.12.2-dev', channel: 'development'), changelog: SAMPLE_CHANGELOG) do
      get :show
    end
    assert_select '.about-badge'
    assert_select '#whats-new h3', text: /Unreleased changes/
  end

  def test_works_without_build_info
    @request.session[:user_id] = 1
    with_info_dir { get :show }
    assert_response :success
    assert_select '.about-missing'
    assert_select '#whats-new', 0
  end

  def test_non_admin_is_refused
    @request.session[:user_id] = 2
    get :show
    assert_response :forbidden
  end

  def test_anonymous_is_sent_to_login
    get :show
    assert_response :redirect
  end
end
