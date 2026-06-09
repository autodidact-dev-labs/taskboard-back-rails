module Api
  module V1
    class ProjectsController < ApplicationController
      before_action :set_project, only: [:show, :update, :destroy]

      # GET /api/v1/projects
      def index
        projects = @current_user.projects
        render json: ProjectSerializer.new(projects).serializable_hash[:data].map { |p| p[:attributes] }
      end

      # GET /api/v1/projects/:id
      def show
        render json: ProjectSerializer.new(@project).serializable_hash[:data][:attributes]
      end

      # POST /api/v1/projects
      def create
        project = @current_user.projects.build(project_params)
        if project.save
          render json: ProjectSerializer.new(project).serializable_hash[:data][:attributes], status: :created
        else
          render json: { errors: project.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH /api/v1/projects/:id
      def update
        if @project.update(project_params)
          render json: ProjectSerializer.new(@project).serializable_hash[:data][:attributes]
        else
          render json: { errors: @project.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/projects/:id
      def destroy
        @project.destroy
        head :no_content
      end

      private

      def set_project
        @project = @current_user.projects.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Proyecto no encontrado" }, status: :not_found
      end

      def project_params
        params.require(:project).permit(:name, :description)
      end
    end
  end
end
