require_relative 'key_line'
require_relative '../recap/lock'
require_relative '../text'
require_relative '../../files'
require_relative '../../homes'
require_relative '../../refusal'

module Dude
  module Local
    module Key
      class KeyEdit
        Lock = Local::Recap::Lock

        def initialize(path, key, words, lock: Lock)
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
