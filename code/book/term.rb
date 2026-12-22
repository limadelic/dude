module Book
  Term = Struct.new(:name, :text) do
    def id
      "term_#{name.downcase.tr(' ', '_')}"
    end
  end
end
