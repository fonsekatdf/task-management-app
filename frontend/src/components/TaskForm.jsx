import { useState } from "react";

const TaskForm = ({ addTask }) => {
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");

  const handleSumbit = (e) => {
    e.preventDefault();

    if (!title.trim()) {
      return;
    }

    const newTask = {
      title,
      description,
      status: "Pending",
    };

    addTask(newTask);

    // clear the form after adding the task
    setTitle("");
    setDescription("");
  };

  return (
    <form className="task-form" onSubmit={handleSumbit}>
      <div className="task-form-heading">
        <div>
          <p className="eyebrow">Quick capture</p>
          <h2>What's on your list?</h2>
        </div>
        <span className="task-form-badge">+ New task</span>
      </div>
      <input
        type="text"
        aria-label="Task title"
        placeholder="Give your task a clear title"
        value={title}
        onChange={(e) => setTitle(e.target.value)}
      />
      <textarea
        aria-label="Task description"
        placeholder="Add a few details (optional)"
        value={description}
        onChange={(e) => setDescription(e.target.value)}
      />

      <button type="submit">Add task</button>
    </form>
  );
};

export default TaskForm;
