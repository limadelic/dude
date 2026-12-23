module Book
  class Sheets
    def initialize(budget:, blocks:)
      @budget = budget
      @blocks = blocks
    end

    def pages
      sheets.each_with_index.map do |sheet, index|
        yield sheet.map(&:last).join, index
      end
    end

    private

    def sheets
      @blocks.each_with_object([[]]) do |block, all|
        all << [] if full?(all.last, block.first)
        all.last << block
      end
    end

    def full?(sheet, rows)
      used = sheet.sum(&:first)
      used.positive? && used + rows > @budget
    end
  end
end
