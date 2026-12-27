class ApplicationForm < Superform::Rails::Form
  class Field < self::Field
    # Includes errors on the association (`parent`) for fields that use its key (`parent_id`).
    def errors
      return [] unless @object.respond_to?(:errors)

      [ key, key.to_s.delete_suffix("_id").to_sym ].uniq.flat_map { @object.errors[it] }
    end
  end

  def Select(name, *, **, &)
    render field(name).select(*, **, &)
  end

  def Input(name, *, **, &)
    render field(name).input(*, **, &)
  end

  def Submit(*, **, &)
    button(*, type: "submit", **, &)
  end

  def Label(name, *, **, &)
    render field(name).label(*, **, &)
  end
end
