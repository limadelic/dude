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
        limits = Limits.new(@record.part('timeout'))
        return save(limits.without(kind, name)) unless minutes

        save(limits.with(kind, name, minutes))
      end

      def save(timeout) = @record.put('timeout', timeout)

      def pictures = Array(@record.part('pictures'))

      def cards = @record.part('cards')

      def rename_dudes(names)
        names.each { |old, new| rename_dude(old, new) }
      end

      private

      def rename_dude(old, new)
        limits = Limits.new(@record.part('timeout'))
        @record.put('timeout', limits.renamed(old, new))
        @record.put('pictures', rename_pics(old, new))
        @record.put('cards', new) if cards == old
      end

      def rename_pics(old, new)
        list = pictures
        return list unless list.include?(old)

        list.map { _1 == old ? new : _1 }.uniq
      end
    end
  end
end
