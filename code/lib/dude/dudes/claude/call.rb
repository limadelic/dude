module Dude
  module Dudes
    class Claude
      class Call
        def initialize(child = Launch::Child)
          @child = child
        end

        def run(*arguments, chdir: '.')
          check(chdir)
          result(*@child.capture3(UNSET, 'claude', *arguments, chdir: chdir))
        rescue Errno::ENOENT
          raise Missing
        end

        private

        def check(chdir)
          return if chdir.nil? || @child.folder?(chdir)

          raise Failed, "no folder #{chdir}"
        end

        def result(out, err, status)
          out.force_encoding(Encoding::UTF_8)
          return out if status.success?

          err.force_encoding(Encoding::UTF_8)
          raise Failed.new(last(err.empty? ? out : err), all: out + err)
        end

        def last(text)
          text.lines.map(&:strip).reject(&:empty?).last.to_s
        end
      end
    end
  end
end
