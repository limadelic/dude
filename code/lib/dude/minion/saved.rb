require_relative '../claude/settings/settings_record'
require_relative 'limits'

module Dude
  class Minion
    class Saved
      SettingsRecord = Claude::Settings::SettingsRecord

      def initialize(record = SettingsRecord.new)
        @record = record
      end

      def limits = Limits.new(@record.part('timeout'))

      def save(timeout) = @record.put('timeout', timeout)

      def pictures = Array(@record.part('pictures'))

      def rename_dudes(names)
        names.each do |old, new|
          @record.put('timeout', limits.renamed(old, new))
          @record.put('pictures', rename_pics(old, new))
        end
      end

      private

      def rename_pics(old, new)
        list = pictures
        return list unless list.include?(old)

        list.map { _1 == old ? new : _1 }.uniq
      end
    end
  end
end
