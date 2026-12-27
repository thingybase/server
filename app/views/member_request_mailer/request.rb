# Asks an account's owner if somebody can join.
class Views::MemberRequestMailer::Request < Views::Base
  def initialize(member_request)
    @member_request = member_request
  end

  def view_template
    p { "#{@member_request.user.name}, with the email address #{@member_request.user.email}, has requested to join the \"#{@member_request.account.name}\" Thingybase account that you own." }
    p do
      plain "You may accept or decline this request at "
      a(href: url) { url }
      plain "."
    end
  end

  def url = new_member_request_review_url(@member_request)
end
