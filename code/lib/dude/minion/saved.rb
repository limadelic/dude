require_relative '../claude/settings/settings_record'
require_relative 'limits'

module Dude
  class Minion
    class Saved
      SettingsRecord = Claude::Settings::SettingsRecord

      def initialize(record = SettingsRecord.new)
        @record = record
      end

      def of(name, dom) = Limits.new(@record.part('timeout')).of(name, dom)

      def change(kind, name, minutes)
        @record.put('timeout') do |old|
          limits = Limits.new(old)
          next limits.without(kind, name) unless minutes

          limits.with(kind, name, minutes)
        end
      end

      def pictures = Array(@record.part('pictures'))

      def cards = @record.part('cards')

      def rename_dudes(names)
        names.each { |old, new| rename_dude(old, new) }
      end

      private

      def rename_dude(old, new)
        @record.put('timeout') { Limits.new(_1).renamed(old, new) }
        @record.put('pictures') { rename_pics(Array(_1), old, new) }
        @record.put('cards') { _1 == old ? new : _1 }
      end

      def rename_pics(list, old, new)
        return list unless list.include?(old)

        list.map { _1 == old ? new : _1 }.uniq
      end
    end
  end
end
