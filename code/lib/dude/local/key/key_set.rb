require_relative 'key_line'
require_relative '../recap/lock'
require_relative '../text'
require_relative '../../files'
require_relative '../../env'
require_relative '../../refusal'

module Dude
  module Local
    module Key
      class KeySet
        Lock = Local::Recap::Lock

        def initialize(path, key, words, lock: Lock)
          @path = path
          @key = key
          @words = words
          @lock = lock
        end

        def call
          @lock.new(@lock.key(@path)).call { edit }
        end

        private

        def edit
          text = read
          line = KeyLine.new(text, @key, @words)
          updated = line.call
          Text.write(@path, updated) unless updated == text
          line.row unless @words
        end

        def read
          Text.read!(@path)
        rescue SystemCallError
          raise Refusal, "cannot read #{Env.tilde(@path)}"
        end
      end
    end
  end
end
