# One-line form for adding lots of items quickly.
class Components::Items::AddForm < ApplicationForm
  def view_template
    div(class: "join w-full max-w-xl") do
      Select :container, class: "join-item select w-32 shrink-0", aria_label: "Type" do |it|
        it.false_option { "Item" }
        it.true_option { "Container" }
      end
      Input :name, type: :text, autofocus: true, placeholder: "Name", aria_label: "Name", class: "join-item input min-w-0 flex-1"
      Submit(class: "join-item btn btn-primary") { "Create" }
    end

    p(class: "text-error mt-2", role: "alert") { model.errors.full_messages.to_sentence } if model.errors.any?
  end
end
