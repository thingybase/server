module Accounts
  class PeopleController < BaseController
    before_action { authorize @account, :edit? }

    class View < Views::Dashboard
      def icon = "basketball-jersey"
      def navigation_key = "People"
    end

    class Index < View
      register_output_helper :local_time_ago

      attr_accessor :members, :invitations, :member_requests

      def title = "People"
      def subtitle = "Control who can help organize or find stuff in the #{@account.name} account"

      def action_template
        LinkButton(new_account_person_path(@account), :primary) { "+ Add people" }
        LinkButton(new_account_invitation_path(@account)) { "Invite by email" }
      end

      def view_template
        div do
          person @account.user.name, @account.user, "Owner", "Account created", @account.created_at, icon: "star"

          @members.each do |member|
            person member.name, member, "Member", "Added", member.created_at
          end

          @invitations.each do |invitation|
            person invitation.name || invitation.email, invitation, "Pending invitation", "Invited", invitation.created_at, icon: "mailer"
          end

          @member_requests.each do |request|
            person request.user.name, new_member_request_review_path(request), "Pending request", "Asked to join", request.created_at, icon: "mailer"
          end
        end
      end

      def person(name, link, role, event, time, icon: "basketball-jersey")
        render Components::List::Card.new(name, link, icon:) do |card|
          card.detail { role }
          card.detail do
            plain "#{event} "
            local_time_ago time
          end
        end
      end
    end

    class New < View
      def title = "Add people"
      def subtitle = "Securely add others to help manage and search this account"

      def view_template
        div(class: "prose") do
          p { "Share the invitation link so people can request to join the account. We'll send you an email when they make the request and you can decide whether or not you want to add them to the account." }
        end

        div(class: "flex flex-col gap-2") do
          label(for: "invitation_link", class: "text-lg font-bold") { "Invitation link" }
          render Components::Stimulus::Clipboard.new do |clipboard|
            div(class: "join w-full") do
              clipboard.input(type: "text", id: "invitation_link", class: "input input-bordered w-full join-item", readonly: true, value: join_url)
              clipboard.button(class: "btn btn-primary join-item") { "Copy link" }
            end
          end
          p(class: "text-sm opacity-75") { "People can only request to join your account from the invitation link. If their request is approved they can access the account." }
        end

        render Components::CopyEmailTemplate.new(data: email_template)
      end

      def join_url = new_account_member_request_url(@account)

      def email_template
        <<~TEXT
          Join my Thingybase account at #{join_url}.

          Here's what it takes to get setup:

          1. Sign up or login to Thingybase with your email address.
          2. Request to join my account at #{join_url}
          3. Once I approve your request, you'll be able to search and manage all the stuff on the account.
        TEXT
      end
    end

    def index
      @members = policy_scope(@account.members).includes(:user)
      @invitations = policy_scope(@account.invitations)
      @member_requests = policy_scope(@account.member_requests).includes(:user)
      render component
    end
  end
end
