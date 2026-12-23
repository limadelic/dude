module Book
  Term = Struct.new(:name, :text) do
    def id
      "term_#{name.downcase.scan(/[a-z0-9]+/).join('_')}"
    end
  end
end
