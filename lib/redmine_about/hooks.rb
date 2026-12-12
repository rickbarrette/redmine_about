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
  class Hooks < Redmine::Hook::ViewListener
    # Pages that come before the user is really in (sign in/out, password and two-factor screens),
    # and the About page, which shows the notes itself
    SKIP_CONTROLLERS = %w[AccountController TwofaController TwofaBackupCodesController RedmineAboutController].freeze

    def view_layouts_base_body_bottom(context = {})
      controller = context[:controller]
      return '' if controller.nil? || SKIP_CONTROLLERS.include?(controller.class.name)
      return '' unless controller.request.get? && !controller.request.xhr?

      user = User.current
      unseen = WhatsNew.unseen_for(user)
      return '' unless unseen

      html = context[:hook_caller].render(partial: 'redmine_about/whats_new', locals: { unseen: unseen })
      WhatsNew.mark_seen(user, unseen.notes)
      html
    rescue StandardError => e
      Rails.logger.warn("[redmine_about] what's new: #{e.class}: #{e.message}")
      ''
    end
  end
end
