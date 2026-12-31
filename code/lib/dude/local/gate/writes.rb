require_relative 'copy'
require_relative 'git'

module Dude
  module Local
    module Gate
      class Writes
        READERS = %w[
          cat head tail less more wc ls stat file diff cmp grep egrep fgrep
          rg cut tr nl od strings md5 shasum basename dirname
          realpath readlink echo printf test cd pwd true false : gh
          dude eli pbcopy open
        ] + ['[', '[[']
        QUIET = READERS + %w[for case in done fi esac]
        INPLACE = /\A-\w*i|\A--in-place|\Ainplace\z/
        OF = /\Aof=(.+)/
        EDITORS = %w[sed awk]
        SHELLS = %w[bash sh zsh]
        SCRIPT_FLAG = /\A-[a-z]*c[a-z]*\z/
        FIND_WRITES = %w[
          -delete -exec -execdir -ok -okdir -fprint -fprint0 -fprintf -fls
        ]

        def initialize(name, args)
          @name = name
          @args = args
        end

        def self.script(words)
          return unless SHELLS.include?(File.basename(words.first.to_s))

          index = words.index { SCRIPT_FLAG.match?(it) }
          words[index + 1].to_s if index
        end

        def targets
          return [] if QUIET.include?(@name) || script?

          specific || @args
        end

        private

        def specific
          return Copy.new(@args).targets if @name == 'cp'
          return @args.filter_map { |arg| arg[OF, 1] } if @name == 'dd'
          return Git.new(@args).targets if @name == 'git'
          return find if @name == 'find'

          inplace if EDITORS.include?(@name)
        end

        def find
          @args.intersect?(FIND_WRITES) ? @args : []
        end

        def inplace
          @args.grep(INPLACE).any? ? @args : []
        end

        def script?
          return false unless SHELLS.include?(@name)

          @args.take_while { it.start_with?('-') }
            .any? { SCRIPT_FLAG.match?(it) }
        end
      end
    end
  end
end
