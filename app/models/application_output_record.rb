class ApplicationOutputRecord < ApplicationRecord
  self.abstract_class = true

  self.default_role = :output
end
