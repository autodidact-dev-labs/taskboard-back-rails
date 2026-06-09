module Api
  module V1
    class TasksController < ApplicationController
      before_action :set_task, only: [:show, :update, :destroy]

      # GET /api/v1/projects/:project_id/tasks
      def index
        project = @current_user.projects.find(params[:project_id])
        tasks = project.tasks
        render json: TaskSerializer.new(tasks).serializable_hash[:data].map { |t| t[:attributes] }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Proyecto no encontrado" }, status: :not_found
      end

      # GET /api/v1/tasks/:id
      def show
        render json: TaskSerializer.new(@task).serializable_hash[:data][:attributes]
      end

      # POST /api/v1/projects/:project_id/tasks
      def create
        project = @current_user.projects.find(params[:project_id])
        task = project.tasks.build(task_params)
        if task.save
          render json: TaskSerializer.new(task).serializable_hash[:data][:attributes], status: :created
        else
          render json: { errors: task.errors.full_messages }, status: :unprocessable_entity
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Proyecto no encontrado" }, status: :not_found
      end

      # PATCH /api/v1/tasks/:id
      def update
        if @task.update(task_params)
          render json: TaskSerializer.new(@task).serializable_hash[:data][:attributes]
        else
          render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/tasks/:id
      def destroy
        @task.destroy
        head :no_content
      end

      private

      def set_task
        # Solo tareas que pertenecen a proyectos del usuario autenticado
        @task = Task.joins(:project).where(projects: { user_id: @current_user.id }).find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Tarea no encontrada" }, status: :not_found
      end

      def task_params
        params.require(:task).permit(:title, :description, :status, :due_date, :assigned_user_id)
      end
    end
  end
end
