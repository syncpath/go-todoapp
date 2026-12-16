package tasks_postgres_repository

import (
	core_postgres_pool "github.com/syncpath/go-todoapp/internal/core/repository/postgres/pool"
)

type TasksRespository struct {
	pool core_postgres_pool.Pool
}

func NewTasksRepository(
	pool core_postgres_pool.Pool,
) *TasksRespository {
	return &TasksRespository{
		pool: pool,
	}
}
