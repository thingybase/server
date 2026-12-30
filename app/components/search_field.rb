class Components::SearchField < Components::Base
  include Phlex::Rails::Helpers::Request

  def initialize(url: nil, autofocus: nil, value: nil, placeholder: "Search", size: nil)
    @size = size
    @url = url
    @value = value
    @autofocus = autofocus
    @placeholder = placeholder
  end

  def before_template
    @value ||= request.params[:search]
  end

  def view_template
    # The margins and padding are set to 0 because the browser is inexplicable
    # adding `margin-block-end` to the end of a form.
    form(action: @url, method: :get, 'data-turbo-method': :get, class: "m-0 p-0 flex flex-row w-full") do
      input(type: :search, name: "search", value: @value, class: [ "input w-full", ("input-sm" if @size == :sm), ("max-w-md" unless @size) ],
        autofocus: @autofocus, placeholder: @placeholder, aria_label: @placeholder)
    end
  end
end
