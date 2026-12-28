require_relative 'key_line'
require_relative '../recap/lock'
require_relative '../text'
require_relative '../../files'
require_relative '../../homes'
require_relative '../../refusal'

module Dude
  module Local
    def self.key_edit(...) = Key.key_edit(...)

    module Key
      def self.key_edit(...) = KeyEdit.new(...)

      class KeyEdit
        def initialize(path, key, words, lock: Recap::Lock)
          @path = path
          @key = key
          @words = words
          @lock = lock
        end

        def call
          @lock.new(@lock.key(@path)).call do
            text = read
            updated = KeyLine.new(text, @key, @words).call
            Files.write(@path, updated) unless updated == text
          end
        end

        private

        def read
          Text.read!(@path)
        rescue SystemCallError
          raise Refusal, "cannot read #{Homes.tilde(@path)}"
        end
      end
    end
  end
end
