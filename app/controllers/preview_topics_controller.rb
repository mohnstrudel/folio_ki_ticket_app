class PreviewTopicsController < ApplicationController
  def index
    @topics = FolioPreview.new(visible_brands).topics
  end

  def show
    @topic = FolioPreview.new(visible_brands).topics.find { |topic| topic[:id] == params[:id] }
    head :not_found unless @topic
  end
end
