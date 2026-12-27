# Tells somebody that they've joined an account.
class Views::MemberRequestMailer::Approval < Views::Base
  def initialize(member, approver)
    @member = member
    @approver = approver
  end

  def view_template
    p { "Good news! #{@approver.name} has approved your request to join the \"#{@member.account.name}\" Thingybase account." }
    p do
      plain "You may now access the account at "
      a(href: url) { url }
      plain "."
    end
  end

  def url = account_url(@member.account)
end
