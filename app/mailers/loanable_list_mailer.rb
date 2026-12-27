class LoanableListMailer < ApplicationMailer
  def request_email(member_request)
    mail_view Views::LoanableListMailer::Request.new(member_request),
      to: member_request.account.user.email,
      subject: "#{member_request.user.name} wants to see #{member_request.loanable_list.name}"
  end

  def approval_email(member, approver)
    mail_view Views::LoanableListMailer::Approval.new(member, approver),
      to: member.user.email,
      subject: "You can now see #{member.loanable_list.name} on Thingybase"
  end
end
