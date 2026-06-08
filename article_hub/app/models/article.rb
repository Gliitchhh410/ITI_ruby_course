class Article < ApplicationRecord
  belongs_to :user
  has_one_attached :image
  before_save :archive_if_reported_often, if: :reports_count_changed?
  private
  def archive_if_reported_often
    if reports_count >= 3
      self.archived = true
    end
  end
end