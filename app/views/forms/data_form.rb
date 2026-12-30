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
      div class: "flex flex-col gap-1.5 max-w-md" do
        yield
      end
    end

    def label(&content)
      content ||= @label || @field.key.to_s.humanize
      render @field.label(class: "text-sm font-medium") do
        render content
      end
    end

    def field(**)
      render @field.input(class: "input w-full", **)
    end

    def hint(&content)
      content ||= @hint
      return unless content

      render @field.label(class: "text-sm text-base-content/60") do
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
      render @field.select(*@collection, class: "select w-full")
    end
  end

  class CheckboxFieldComponent < FieldComponent
    class Field < Components::Base
      def initialize(field)
        @field = field
      end

      def checkbox
        render @field.checkbox(class: "checkbox checkbox-sm")
      end

      def label(&)
        span(&)
      end

      def view_template
        render @field.label class: "flex flex-row items-start gap-2.5 text-sm" do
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
        legend(class: "mb-1.5 text-sm font-medium") { @label }
        div(class: "grid grid-cols-5 gap-2 sm:grid-cols-8 lg:grid-cols-12") do
          @icons.each { icon_template(it) }
        end
        p(class: "text-sm text-error", role: "alert") { @field.errors.to_sentence.upcase_first } if @field.errors.any?
      end
    end

    def icon_template(icon)
      id = "#{@field.dom.id}_#{icon.key}"

      div(class: "aspect-square") do
        input(type: "radio", id:, name: @field.dom.name, value: icon.key, checked: @field.value == icon.key, class: "sr-only peer")
        label(for: id, class: "flex size-full cursor-pointer items-center justify-center rounded-field border border-transparent bg-base-200 p-3 transition-colors hover:bg-base-300 peer-checked:border-base-content peer-checked:bg-accent/40 peer-focus-visible:outline-2") do
          render Components::Icon.new(icon.key, class: "w-fit")
        end
      end
    end
  end

  def around_template(&form)
    super do
      div class: "flex flex-col gap-5", &form
    end
  end
end
