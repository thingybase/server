class AccountTemplateMailer < ApplicationMailer
  before_action { @account = params[:account] }

  def home_welcome_email
    mail_view Views::AccountTemplateMailer::HomeWelcome.new(@account),
      to: @account.user.email,
      subject: "Welcome to your #{@account.name} account"
  end

  def home_invite_users_email
    mail_view Views::AccountTemplateMailer::HomeInviteUsers.new(@account),
      to: @account.user.email,
      subject: "Join my #{@account.name} account"
  end
end
