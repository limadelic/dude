require_relative 'claude'
require_relative 'job_id'
require_relative 'parked'
require_relative 'transcript_file'

module Dude
  module Dudes
    class Unpark
      def initialize(name, parked = Parked.new, folder = nil)
        @name = name
        @parked = parked
        @folder = folder
      end

      def call
        row = @parked.read[@name]
        return unless row

        resume(row)
      end

      private

      def resume(row)
        check_transcript(row['id'])
        JobId.launch(
          '--bg', '--name', @name, '--resume', row['id'],
          *row.fetch('flags', []),
          chdir: File.expand_path(@folder || row['cwd'])
        )
      end

      def check_transcript(id)
        return if TranscriptFile.new(id).exist?

        raise Claude::Failed, "no transcript #{id}"
      end
    end
  end
end
