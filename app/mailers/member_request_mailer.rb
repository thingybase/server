class MemberRequestMailer < ApplicationMailer
  def account_request_email(request)
    mail_view Views::MemberRequestMailer::Request.new(request),
      to: request.account.user.email,
      subject: "#{request.user.name} requests to join your account"
  end

  def account_approval_email(member, approver)
    mail_view Views::MemberRequestMailer::Approval.new(member, approver),
      to: member.user.email,
      subject: "You have been approved to join the #{member.account.name} Thingybase account"
  end
end
