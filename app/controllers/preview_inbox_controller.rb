class PreviewInboxController < ApplicationController
  def show
    @tickets = FolioPreview.new(visible_brands).inbox
  end
end
