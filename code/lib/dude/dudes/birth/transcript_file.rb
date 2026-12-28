require_relative '../../env'
require_relative '../../files'

module Dude
  module Dudes
    def self.log_file(...) = Birth.log_file(...)

    module Birth
      def self.log_file(...) = TranscriptFile.new(...)
      def self.log_class = TranscriptFile

      class TranscriptFile
        def initialize(id)
          @id = id
        end

        def exist?
          Files.glob("#{Env.claude}/projects/*/#{@id}.jsonl").any?
        end
      end
    end
  end
end
