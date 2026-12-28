require_relative '../files'

module Dude
  module Dom
    def self.assignment(...) = Assignment.new(...)
    def self.assigner(...) = Assignment.new(...)
    def self.fork_mark(...) = Assignment.fork_mark(...)

    class Assignment
      def self.fork_mark = FORK

      FORK = ' ⑂ '

      def initialize(doms)
        @doms = doms
      end

      def dom_of(row)
        named(row) || placed(row)
      end

      private

      def named(row)
        base = row['name'].to_s.split(FORK).first.to_s
        found = @doms.find do |dom|
          base == dom['name'] || base.start_with?("#{dom['name']}.")
        end
        found&.dig('name')
      end

      def placed(row)
        cwd = real(row['cwd'].to_s)
        held = @doms.select do |dom|
          dom['path'] && holds?(real(dom['path']), cwd)
        end
        held.max_by { |dom| real(dom['path']).size }&.dig('name')
      end

      def holds?(path, cwd)
        cwd == path || cwd.start_with?("#{path}/")
      end

      def real(path)
        Files.realpath(path)
      rescue SystemCallError
        path
      end
    end
  end
end
