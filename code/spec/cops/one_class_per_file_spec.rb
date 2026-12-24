require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../cops/one_class_per_file'

RSpec.describe RuboCop::Cop::Dude::OneClassPerFile, :config do
  include RuboCop::RSpec::ExpectOffense

  it 'flags a second sibling class' do
    expect_offense(<<~RUBY)
      class First; end
      class Second; end
            ^^^^^^ One class or module per file.
    RUBY
  end

  it 'flags a class nested in a class that has a method' do
    expect_offense(<<~RUBY)
      class Outer
        def run; end
        class Inner
              ^^^^^ One class or module per file.
        end
      end
    RUBY
  end

  it 'flags a class in a module that has a constant' do
    expect_offense(<<~RUBY)
      module Util
        VERSION = 1
        class Helper
              ^^^^^^ One class or module per file.
        end
      end
    RUBY
  end

  it 'flags a class in a module that has a class method' do
    expect_offense(<<~RUBY)
      module Util
        def self.run; end
        class Helper
              ^^^^^^ One class or module per file.
        end
      end
    RUBY
  end

  it 'accepts one class in nested modules' do
    expect_no_offenses(<<~RUBY)
      module Outer
        module Inner
          class Only
          end
        end
      end
    RUBY
  end

  it 'accepts an empty error class inside a namespace' do
    expect_no_offenses(<<~RUBY)
      module Dude
        class Agents
          class Error < StandardError
          end
        end
      end
    RUBY
  end

  it 'accepts a module with only methods' do
    expect_no_offenses(<<~RUBY)
      module Helpers
        def self.run; end
        def helper; end
      end
    RUBY
  end
end
