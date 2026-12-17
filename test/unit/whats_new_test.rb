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

class WhatsNewUnitTest < ActiveSupport::TestCase
  include RedmineAboutTestHelper
  fixtures :users, :email_addresses, :user_preferences

  def setup
    Setting.plugin_redmine_about = { 'whats_new' => '1' }
  end

  def test_unseen_until_marked_seen
    user = User.find(2)
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      unseen = RedmineAbout::WhatsNew.unseen_for(user)
      assert_equal '2026.12.0', unseen.notes.version
      assert_equal 1, unseen.notes.items.size
      assert_empty unseen.highlight, 'a new version highlights nothing'
      RedmineAbout::WhatsNew.mark_seen(user, unseen.notes)
      assert_nil RedmineAbout::WhatsNew.unseen_for(User.find(2))
    end
  end

  def test_a_user_made_after_the_build_skips_this_versions_notes
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do |dir|
      user = User.find(2)
      user.update_column(:created_on, Time.utc(2026, 12, 11)) # after built_at, 2026-12-10 14:05
      assert_nil RedmineAbout::WhatsNew.unseen_for(user), 'joined on this version'
      assert_equal '2026.12.0', User.find(2).pref[RedmineAbout::WhatsNew::PREF]['version'], 'marked seen'

      File.write(File.join(dir, 'build.json'), sample_build(version: '2026.12.1', built_at: '2026-12-12T09:00:00Z').to_json)
      unseen = RedmineAbout::WhatsNew.unseen_for(User.find(2))
      assert_equal '2026.12.1', unseen&.notes&.version, 'the next update shows'
    end
  end

  def test_a_user_made_before_the_build_still_sees_it
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      user = User.find(2)
      user.update_column(:created_on, Time.utc(2026, 12, 9))
      assert RedmineAbout::WhatsNew.unseen_for(user)
    end
  end

  def test_dev_build_uses_unreleased_notes
    with_info_dir(build: sample_build(version: '2026.12.1-dev'), changelog: SAMPLE_CHANGELOG) do
      unseen = RedmineAbout::WhatsNew.unseen_for(User.find(2))
      assert unseen.notes.release.unreleased?
    end
  end

  def test_nothing_for_anonymous_or_password_change_or_missing_info
    with_info_dir(build: sample_build, changelog: SAMPLE_CHANGELOG) do
      assert_nil RedmineAbout::WhatsNew.unseen_for(User.anonymous)
      user = User.find(2)
      user.must_change_passwd = true
      assert_nil RedmineAbout::WhatsNew.unseen_for(user)
    end
    with_info_dir(changelog: SAMPLE_CHANGELOG) do
      assert_nil RedmineAbout::WhatsNew.unseen_for(User.find(2))
    end
  end

  def test_items_added_to_the_same_version_are_highlighted
    user = User.find(2)
    with_info_dir(build: sample_build, changelog: FOLD_V1) do |dir|
      RedmineAbout::WhatsNew.mark_seen(user, RedmineAbout::WhatsNew.unseen_for(user).notes)

      write_changelog(dir, FOLD_V1.sub('Runs on Redmine 7.0.4.', 'Runs on Redmine 7.0.5.'))
      assert_nil RedmineAbout::WhatsNew.unseen_for(User.find(2)), 'text outside the lists changed'

      write_changelog(dir, FOLD_V1.sub("- **Chat**: voice\n", "- **Chat**: voice\n- **Calendar**: drag\n")
                                  .sub('- Old fix', '- Old fix, reworded'))
      unseen = RedmineAbout::WhatsNew.unseen_for(User.find(2))
      assert_equal 2, unseen.highlight.size
      html = RedmineAbout::WhatsNew.highlighted_html(unseen.notes, unseen.highlight, 'New')
      doc = Nokogiri::HTML::DocumentFragment.parse(html)
      marked = doc.css('li.about-new').map { |li| li.text.squish }
      assert_equal ['NewCalendar: drag', 'NewOld fix, reworded with a sub-item'], marked
      assert_equal 2, doc.css('li.about-new > span.about-new-badge').size
      assert_equal 1, doc.css('li:not(.about-new)').count { |li| li.text.include?('voice') }
    end
  end

  FOLD_V1 = <<~MD.freeze
    ## 2026.12.0 - 2026-12-10

    Runs on Redmine 7.0.4.

    ### New
    - **Chat**: voice

    ### Fixed
    - Old fix
      - with a sub-item
  MD

  private

  def write_changelog(dir, text)
    File.write(File.join(dir, 'CHANGELOG.md'), text)
    t = Time.now + rand(1000) + 1
    File.utime(t, t, File.join(dir, 'CHANGELOG.md'))
  end
end
