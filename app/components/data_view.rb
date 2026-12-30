class Components::DataView < Components::Base
  register_output_helper :local_time

  def initialize(model)
    @model = model
  end

  def view_template
    dl(class: "grid max-w-xl grid-cols-[minmax(7rem,auto)_1fr] border-t border-base-300 text-sm") do
      yield
    end
  end

  def field(key, &content)
    dt(class: "border-b border-base-300 py-3 pr-8 text-base-content/60") { key.to_s.humanize }
    dd(class: "border-b border-base-300 py-3") do
      if content
        render content
      else
        value = @model.send(key)
        value.respond_to?(:strftime) ? local_time(value) : plain(value.to_s)
      end
    end
  end
end
