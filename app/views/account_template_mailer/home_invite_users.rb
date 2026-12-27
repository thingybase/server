# Something for the account's owner to forward to their family.
class Views::AccountTemplateMailer::HomeInviteUsers < Views::Base
  def initialize(account)
    @account = account
  end

  def view_template
    p { "Forward to family members you'd like to add to your Thingybase account so they can help find, manage, and organize stuff around the house." }
    hr
    p { "Hi!" }
    p { "I just created the #{@account.name} account on Thingybase and thought you'd like to join and help keep things organized around the house." }
    p { "Here's what it takes to get setup" }
    ol do
      li { "Sign up or login to Thingybase with your email address." }
      li do
        plain "Request to join my account at "
        a(href: url) { url }
      end
      li { "Once I approve your request, you'll be able to search and manage all the stuff on the account." }
    end
    p { "Let's do this!" }
  end

  def url = new_account_member_request_url(@account)
end
