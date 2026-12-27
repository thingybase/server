# frozen_string_literal: true

# Public pages outside of an account.
class Views::App < Views::Base
  def title = "Thingybase"

  def around_template
    render Views::Layouts::App.new(title:) do
      super
    end
  end
end
