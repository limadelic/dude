require_relative '../../paint'
require_relative '../../dom/jobs/sort'

module Dude
  module Dudes
    module Birth
      module Forks
        class Look
          Sort = Dom::Jobs::Sort

          def initialize(dude)
            @dude = dude
          end

          def call(id)
            color = Paint.job_of(@dude.id)&.dig(:color)
            Paint.new(id, color).call if color
            Sort.new(@dude.dom).call if @dude.dom
          end
        end
      end
    end
  end
end
