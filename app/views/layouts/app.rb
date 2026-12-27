# frozen_string_literal: true

# Pages outside of an account, with navigation at the top and bottom.
class Views::Layouts::App < Views::Layouts::Base
  def view_template
    super do
      render Components::Header.new
      yield
      render Components::Footer.new
    end
  end
end
