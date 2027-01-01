require_relative 'copy'
require_relative 'git'
require_relative 'sort'

module Dude
  module Local
    module Gate
      class Writes
        TARGETS = { 'cp' => Copy, 'git' => Git, 'sort' => Sort }
        READERS = %w[
          cat head tail less more wc ls stat file diff cmp grep egrep fgrep
          rg cut tr nl od strings md5 shasum basename dirname
          realpath readlink echo printf test cd pwd true false : gh
          dude eli pbcopy open jq bat
        ] + ['[', '[[']
        QUIET = READERS + %w[for case in done fi esac]
        INPLACE = /\A-\w*i|\A--in-place|\Ainplace\z/
        OF = /\Aof=(.+)/
        EDITORS = %w[sed awk]
        SHELLS = %w[bash sh zsh]
        SCRIPT_FLAG = /\A-[a-z]*c[a-z]*\z/
        FIND_WRITES = %w[-delete -fprint -fprint0 -fprintf -fls]
        EXECS = %w[-exec -execdir -ok -okdir]

        def initialize(name, args)
          @name = name
          @args = args
        end

        def self.script(words)
          return unless SHELLS.include?(File.basename(words.first.to_s))

          index = words.index { SCRIPT_FLAG.match?(_1) }
          words[index + 1].to_s if index
        end

        def targets
          return [] if QUIET.include?(@name) || script?

          specific || @args
        end

        private

        def specific
          klass = TARGETS[@name]
          return klass.new(@args).targets if klass
          return @args.filter_map { |arg| arg[OF, 1] } if @name == 'dd'
          return find if @name == 'find'

          inplace if EDITORS.include?(@name)
        end

        def find
          writes = @args.intersect?(FIND_WRITES) || execs_write?
          writes ? @args : []
        end

        def execs_write?
          @args.each_index.any? do |index|
            EXECS.include?(@args[index]) &&
              exec_writes?(@args[index + 1], @args.drop(index + 2))
          end
        end

        def exec_writes?(program, rest)
          name = File.basename(program.to_s)
          SHELLS.include?(name) || Writes.new(name, rest).targets.any?
        end

        def inplace
          @args.grep(INPLACE).any? ? @args : []
        end

        def script?
          return false unless SHELLS.include?(@name)

          @args.take_while { _1.start_with?('-') }
            .any? { SCRIPT_FLAG.match?(_1) }
        end
      end
    end
  end
end
