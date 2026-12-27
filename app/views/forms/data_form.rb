class DataForm < ApplicationForm
  def Field(name, *, **, &)
    render FieldComponent.new(field(name), *, **, &)
  end

  def TextField(name, *, **, &)
    render TextFieldComponent.new(field(name), *, **), &
  end

  def SelectField(name, *, **, &)
    render SelectFieldComponent.new(field(name), *, **), &
  end

  def IconField(name, icons, **)
    render IconFieldComponent.new(field(name), icons, **)
  end

  def CheckboxField(name, *, **, &)
    render CheckboxFieldComponent.new(field(name), *, **), &
  end

  def Submit(*, **, &)
    super(*, class: "btn btn-primary self-start", **, &)
  end

  class FieldComponent < Components::Base
    def initialize(field, label: nil, hint: nil)
      @field = field
      @label = label
      @hint = hint
    end

    def around_template(&)
      div class: "flex flex-col gap-1 max-w-md" do
        yield
      end
    end

    def label(&content)
      content ||= @label || @field.key.to_s.titleize
      render @field.label(class: "font-bold") do
        render content
      end
    end

    def field(**)
      render @field.input(class: "input input-bordered w-full", **)
    end

    def hint(&content)
      content ||= @hint
      return unless content

      render @field.label(class: "text-sm opacity-75") do
        render content
      end
    end

    def view_template
      if block_given?
        yield
      else
        label
        field
        hint
      end

      error
    end

    def error
      return if @field.errors.empty?

      p(class: "text-sm text-error", role: "alert") { @field.errors.to_sentence.upcase_first }
    end
  end

  class TextFieldComponent < FieldComponent
    def initialize(field, type: :text, **)
      super(field, **)
      @type = type
    end

    def field(**)
      super(type: @type, **)
    end
  end

  class SelectFieldComponent < FieldComponent
    def initialize(field, collection, *, **)
      super(field, *, **)
      @collection = Array(collection)
    end

    def field
      render @field.select(*@collection, class: "select select-bordered w-full")
    end
  end

  class CheckboxFieldComponent < FieldComponent
    class Field < Components::Base
      def initialize(field)
        @field = field
      end

      def checkbox
        render @field.checkbox(class: "checkbox")
      end

      def label(&)
        span(&)
      end

      def view_template
        render @field.label class: "flex flex-row gap-2" do
          yield
        end
      end
    end

    def field(&input)
      if block_given?
        render Field.new(@field), &input
      else
        render @field.input(type: :checkbox, class: "checkbox")
      end
    end
  end

  # Picks one of many icons.
  class IconFieldComponent < Components::Base
    def initialize(field, icons, label:)
      @field = field
      @icons = icons
      @label = label
    end

    def view_template
      fieldset(class: "flex flex-col gap-1") do
        legend(class: "font-bold") { @label }
        div(class: "grid grid-cols-4 sm:grid-cols-6 lg:grid-cols-12 gap-4") do
          @icons.each { icon_template(it) }
        end
        p(class: "text-sm text-error", role: "alert") { @field.errors.to_sentence.upcase_first } if @field.errors.any?
      end
    end

    def icon_template(icon)
      id = "#{@field.dom.id}_#{icon.key}"

      div(class: "size-16") do
        input(type: "radio", id:, name: @field.dom.name, value: icon.key, checked: @field.value == icon.key, class: "sr-only peer")
        label(for: id, class: "card bg-base-200 shadow p-4 peer-checked:bg-accent peer-checked:scale-105 peer-focus-visible:ring hover:scale-105 transition hover:bg-base-300") do
          render Components::Icon.new(icon.key, class: "w-fit")
        end
      end
    end
  end

  def around_template(&form)
    super do
      div class: "flex flex-col gap-4", &form
    end
  end
end
