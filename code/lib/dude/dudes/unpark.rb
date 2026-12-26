require_relative 'claude'
require_relative 'job_id'
require_relative 'parked'
require_relative 'resume_flags'
require_relative 'transcript_file'

module Dude
  module Dudes
    class Unpark
      def initialize(name, parked = Parked.new, folder = nil, registry = nil)
        @name = name
        @parked = parked
        @folder = folder
        @registry = registry || ResumeFlags.default_registry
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
          *flags(row),
          chdir: File.expand_path(@folder || row['cwd'])
        )
      end

      def flags(row)
        saved = row.fetch('flags', [])
        return saved if saved.include?('--settings')

        saved + ResumeFlags.settings(@name, @registry)
      end

      def check_transcript(id)
        return if TranscriptFile.new(id).exist?

        raise Claude::Failed, "no transcript #{id}"
      end
    end
  end
end
