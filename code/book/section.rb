module Book
  class Section
    attr_reader :id, :number

    def initialize(number:, id:, kind:, body: nil)
      @number = number
      @id = id
      @kind = kind
      @body = body
    end

    def to_s
      %(<section class="page #{side} #{@kind}" id="#{@id}">#{content}</section>)
    end

    private

    def side
      @number.even? ? 'left' : 'right'
    end

    def content
      return '' unless @body

      %(<div class="text">#{@body}</div><footer>#{@number}</footer>)
    end
  end
end
