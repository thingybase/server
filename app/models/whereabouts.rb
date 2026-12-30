# Says where the things a search found are, in sentences to be read out loud.
class Whereabouts
  # More than this many is a list nobody wants to hear.
  LIMIT = 3

  def initialize(search, within:)
    @search = search
    @within = within
  end

  def to_s
    return "What are you looking for?" if @search.phrase.blank?

    items = @search.items.order(:name).limit(LIMIT + 1).to_a
    return "I couldn't find #{@search.phrase} in #{@within}." if items.empty?

    sentences = items.first(LIMIT).map { place it }
    sentences << "There are more. Search in Thingybase to see them all." if items.size > LIMIT
    sentences.join(" ")
  end

  private
    # "Camping stove is in Camping bin, in Metal shelf, in Garage."
    def place(item)
      containers = item.ancestors.map(&:name)
      return "#{item.name} isn't in a container." if containers.empty?

      "#{item.name} is in #{containers.join(", in ")}."
    end
end
