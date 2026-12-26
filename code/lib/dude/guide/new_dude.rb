require_relative '../dudes/claude/missing'
require_relative '../dudes/paint'
require_relative '../helpers/new_command'
require_relative '../name'
require_relative '../transcript/dude_registry'
require_relative 'failed'
require_relative 'on_dude'
require_relative 'read_shapes'
require_relative 'reject'
require_relative 'typed'

module Dude
  module Guide
    class NewDude
      TAIL = OnDude::FREE_TAIL
      COLOR = ['color', Dudes::Paint::COLOR]
      FORMS = [[], [:name], COLOR, [:name, *COLOR]]
      WORD = /\A[[:alnum:]_.]+\z/

      def initialize(words)
        @verb, *@rest = words
        @rest[0] = @rest[0].delete_prefix('@') if @rest.any?
      end

      def question
        refuse(Typed.refusal([@verb, *@rest])) unless form?
        check
        text
      rescue Dudes::Claude::Missing, SystemExit => e
        refuse("#{e.message}\n")
      end

      def text
        old = dude.moved
        return moving(*old) if old

        "This makes #{dude.name} in #{folder} and starts it #{TAIL}"
      end

      def form? = @verb == 'new' && FORMS.any? { fits?(_1) }

      private

      def refuse(text) = raise(Reject.new(422, text))

      def check
        other = dude.blocked
        raise Failed, twin_there(other) if other
        raise Failed, there if dude.taken?
      end

      def moving(old, free)
        "An old dude has the name #{old}, so it gets the name #{free}. " \
          "This makes a new #{dude.name} in #{folder} and starts it #{TAIL}"
      end

      def there = "failed: #{dude.name} is there already\n"

      def twin_there(other) = "failed: #{other} is there already\n"

      def fits?(form)
        form.size == @rest.size && form.zip(@rest).all? do |slot, word|
          slot == :name ? name?(word) : slot === word
        end
      end

      def name?(word)
        Name::SINGLE.match?(word) && WORD.match?(word) &&
          word.match?(/[[:alnum:]]/) && !ReadShapes.reserved.include?(word)
      end

      def dude
        @dude ||= Helpers::NewCommand.new([@verb, *@rest], registry).dude
      end

      def registry = Transcript::DudeRegistry.new.tap(&:load)

      def folder
        path = dude.folder
        home = real(Dir.home)
        full = real(path)
        return path unless full == home || full.start_with?("#{home}/")

        "~#{full.delete_prefix(home)}"
      end

      def real(path)
        return File.realpath(path) if File.exist?(path)

        File.join(real(File.dirname(path)), File.basename(path))
      end
    end
  end
end
