require_relative 'claude'
require_relative 'parked'
require_relative 'transcript_file'

module Dude
  module Silo
    class Unpark
      def initialize(name, parked = Parked.new)
        @name = name
        @parked = parked
      end

      def call
        row = @parked.read[@name]
        return unless row

        resume(row)
        @parked.delete(@name)
        true
      end

      private

      def resume(row)
        check_transcript(row['id'])
        Claude.run(
          '--bg', '--name', @name, '--resume', row['id'],
          *row.fetch('flags', []), chdir: row['cwd']
        )
      end

      def check_transcript(id)
        return if TranscriptFile.new(id).exist?

        raise Claude::Failed, "no transcript #{id}"
      end
    end
  end
end
