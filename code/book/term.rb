require_relative 'slug'

module Book
  Term = Struct.new(:name, :text) do
    def id
      "term_#{Slug.of(name)}"
    end
  end
end
