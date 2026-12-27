# Link that people can copy and share.
class Components::InvitationLink < Components::Base
  def initialize(url, hint:)
    @url = url
    @hint = hint
  end

  def view_template
    div(class: "flex flex-col gap-2") do
      label(for: "invitation_link", class: "text-lg font-bold") { "Invitation link" }
      render Components::Stimulus::Clipboard.new do |clipboard|
        div(class: "join w-full") do
          clipboard.input(type: "text", id: "invitation_link", class: "input input-bordered w-full join-item", readonly: true, value: @url)
          clipboard.button(class: "btn btn-primary join-item") { "Copy link" }
        end
      end
      p(class: "text-sm opacity-75") { @hint }
    end
  end
end
