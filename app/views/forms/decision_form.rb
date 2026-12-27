# Accepts or declines something with one button each.
class DecisionForm < ApplicationForm
  def initialize(model, accept: "Accept", decline: "Decline", **)
    super(model, **)
    @accept = accept
    @decline = decline
  end

  def view_template
    yield if block_given?

    status = field(:status).dom.name

    div(class: "flex flex-row gap-2") do
      button(type: "submit", name: status, value: "accept", class: "btn btn-primary") { @accept }
      button(type: "submit", name: status, value: "decline", class: "btn btn-outline") { @decline }
    end
  end
end
