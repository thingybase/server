# frozen_string_literal: true

class Components::Stats < Components::Base
  class Stat < Components::Base
    def view_template
      div(class: "stat"){
        yield
      }
    end

    def title(&)
      div(class: "stat-title", &)
    end

    def value(&)
      div(class: "stat-value text-3xl font-semibold tracking-tight", &)
    end

    def cached_value(*, **, &)
      # @account, :count
      # ** expires_in: 1.hour
      cache(*, **) { value(&) }
    end
  end

  def initialize(*, **attributes, &)
    super(*, &)
    @attributes = attributes
  end

  def view_template
    div(class: "stats border border-base-300 md:col-span-3", **@attributes){
      yield
    }
  end

  def stat(*, **, &)
    render(Stat.new(*, **), &)
  end
  alias :add :stat
end
