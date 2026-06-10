class Article < ApplicationRecord
  belongs_to :user
  has_one_attached :image

  # The callback requested in the task
  before_save :archive_if_highly_reported

  private

  def archive_if_highly_reported
    # A simple, straightforward check
    if self.reports_count >= 3
      self.status = "archived"
      self.is_public = false # Hide it from the public feed
    end
  end
end