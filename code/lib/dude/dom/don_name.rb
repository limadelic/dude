require_relative 'don'

module Dude
  module Dom
    class DonName
      def initialize(name, label, registry)
        @name = name
        @label = label
        @registry = registry
      end

      def call
        silo_don || claimed_don || @name
      end

      private

      def silo_don
        @registry.doms.dig(@name, 'don') || same_name_silo
      end

      def same_name_silo
        @name if @registry.roster.key?(@name)
      end

      def claimed_don
        return unless @label

        Don.new(File.expand_path(@label)).name
      end
    end
  end
end
