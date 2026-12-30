import React, { useState, useEffect } from 'react';
import { useAuthenticator } from '@aws-amplify/ui-react';
import { fetchAuthSession } from 'aws-amplify/auth';
import axios from 'axios';
import { awsConfig } from './config';

function App() {
  const { signOut, user } = useAuthenticator();
  const [notes, setNotes] = useState([
    {
      noteId: 'demo-1',
      title: 'Team Meeting - Q1 Planning',
      content: 'Discuss Q1 goals, budget allocation, and project timelines. Prepare presentation slides and review team feedback from last quarter.',
      userId: 'demo'
    },
    {
      noteId: 'demo-2',
      title: 'Grocery Shopping',
      content: 'Buy milk, eggs, bread, chicken, vegetables, fruits, coffee, and pasta. Don\'t forget to check if we need paper towels and cleaning supplies.',
      userId: 'demo'
    },
    {
      noteId: 'demo-3',
      title: 'Dentist Appointment',
      content: 'Scheduled for March 5th at 2:30 PM. Remember to bring insurance card and arrive 10 minutes early for paperwork.',
      userId: 'demo'
    },
    {
      noteId: 'demo-4',
      title: 'Website Redesign Ideas',
      content: 'Update homepage layout, improve mobile responsiveness, add dark mode toggle, optimize images for faster loading, and implement new color scheme.',
      userId: 'demo'
    },
    {
      noteId: 'demo-5',
      title: 'Book Club - March Reading',
      content: 'Finish reading "The Midnight Library" by Matt Haig. Meeting is on March 15th. Prepare discussion points about parallel universes theme.',
      userId: 'demo'
    },
    {
      noteId: 'demo-6',
      title: 'Car Maintenance',
      content: 'Schedule oil change, check tire pressure, replace windshield wipers, and get the AC system inspected before summer.',
      userId: 'demo'
    },
    {
      noteId: 'demo-7',
      title: 'Birthday Gift for Mom',
      content: 'Mom\'s birthday is March 20th. Ideas: spa gift certificate, gardening tools set, or that cookbook she mentioned. Order by March 10th for delivery.',
      userId: 'demo'
    },
    {
      noteId: 'demo-8',
      title: 'Learn AWS Certification',
      content: 'Complete AWS Solutions Architect course modules. Practice with hands-on labs, review security best practices, and schedule exam for April.',
      userId: 'demo'
    }
  ]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [newNote, setNewNote] = useState({ title: '', content: '' });
  const [editingNote, setEditingNote] = useState(null);
  const [audioGenerating, setAudioGenerating] = useState(null);
  const [theme, setTheme] = useState('gradient');
  const [showCreateModal, setShowCreateModal] = useState(false);

  useEffect(() => {
    loadNotes();
  }, []);

  useEffect(() => {
    document.body.className = theme;
  }, [theme]);

  const toggleTheme = () => {
    setTheme(prev => {
      if (prev === 'gradient') return 'light';
      if (prev === 'light') return 'dark';
      return 'gradient';
    });
  };

  const getAuthHeaders = async () => {
    const session = await fetchAuthSession();
    return {
      Authorization: `Bearer ${session.tokens.idToken}`,
    };
  };

  const loadNotes = async () => {
    try {
      setLoading(true);
      const headers = await getAuthHeaders();
      const response = await axios.get(`${awsConfig.apiEndpoint}notes`, { headers });
      setNotes(response.data.notes);
      setError(null);
    } catch (err) {
      setError('Failed to load notes: ' + err.message);
    } finally {
      setLoading(false);
    }
  };

  const createNote = async (e) => {
    e.preventDefault();
    if (!newNote.title || !newNote.content) return;

    try {
      const headers = await getAuthHeaders();
      await axios.post(`${awsConfig.apiEndpoint}notes`, newNote, { headers });
      setNewNote({ title: '', content: '' });
      setShowCreateModal(false);
      loadNotes();
    } catch (err) {
      setError('Failed to create note: ' + err.message);
    }
  };

  const updateNote = async (noteId, updates) => {
    try {
      const headers = await getAuthHeaders();
      await axios.put(`${awsConfig.apiEndpoint}notes/${noteId}`, updates, { headers });
      setEditingNote(null);
      loadNotes();
    } catch (err) {
      setError('Failed to update note: ' + err.message);
    }
  };

  const deleteNote = async (noteId) => {
    if (!confirm('Are you sure you want to delete this note?')) return;

    try {
      const headers = await getAuthHeaders();
      await axios.delete(`${awsConfig.apiEndpoint}notes/${noteId}`, { headers });
      loadNotes();
    } catch (err) {
      setError('Failed to delete note: ' + err.message);
    }
  };

  const generateAudio = async (noteId, text) => {
    try {
      setAudioGenerating(noteId);
      const headers = await getAuthHeaders();
      const response = await axios.post(
        `${awsConfig.apiEndpoint}notes/${noteId}/audio`,
        { text, voiceId: 'Joanna', languageCode: 'en-US' },
        { headers }
      );
      
      setNotes(notes.map(note => 
        note.noteId === noteId 
          ? { ...note, audioUrl: response.data.audioUrl }
          : note
      ));
    } catch (err) {
      setError('Failed to generate audio: ' + err.message);
    } finally {
      setAudioGenerating(null);
    }
  };

  if (loading) {
    return <div className="loading">Loading notes...</div>;
  }

  return (
    <div className="app-container">
      <div className="header">
        <h1>📝 To-Do Notes</h1>
        <div className="header-actions">
          <button onClick={() => setShowCreateModal(true)} className="btn btn-primary" style={{ marginRight: '15px' }}>
            ➕
          </button>
          <button onClick={toggleTheme} className="theme-toggle" style={{ marginRight: '15px' }}>
            ⚙️
          </button>
          <span style={{ marginRight: '20px', color: theme === 'dark' ? 'white' : '#666' }}>
            Welcome, {user.signInDetails?.loginId}
          </span>
          <button onClick={signOut} className="sign-out-btn">
            Sign Out
          </button>
        </div>
      </div>

      {error && <div className="error">{error}</div>}

      <div className="notes-section">
        <div className="notes-container">
          {notes.map((note) => (
            <div key={note.noteId} className="note-card">
              {editingNote?.noteId === note.noteId ? (
                <EditNoteForm
                  note={editingNote}
                  onSave={(updates) => updateNote(note.noteId, updates)}
                  onCancel={() => setEditingNote(null)}
                />
              ) : (
                <>
                  <h3>{note.title}</h3>
                  <p>{note.content}</p>

                  {note.audioUrl && (
                    <audio controls src={note.audioUrl} style={{ width: '100%', marginBottom: '10px' }}>
                      Your browser does not support audio.
                    </audio>
                  )}

                  <div className="note-actions">
                    <button onClick={() => setEditingNote(note)} className="btn btn-primary">E</button>
                    <button onClick={() => deleteNote(note.noteId)} className="btn btn-danger">🗑️</button>
                    {!note.audioUrl && (
                      <button
                        onClick={() => generateAudio(note.noteId, note.content)}
                        className="btn btn-success"
                        disabled={audioGenerating === note.noteId}
                      >
                        {audioGenerating === note.noteId ? '🔄' : '🔊'}
                      </button>
                    )}
                  </div>
                </>
              )}
            </div>
          ))}
        </div>
      </div>

      {showCreateModal && (
        <div className="modal" onClick={() => setShowCreateModal(false)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            <div className="modal-header">
              <h3>Create New Note</h3>
              <button onClick={() => setShowCreateModal(false)} className="close-btn">
                ×
              </button>
            </div>
            <form onSubmit={createNote}>
              <div className="form-group">
                <label>Title</label>
                <input
                  type="text"
                  value={newNote.title}
                  onChange={(e) => setNewNote({ ...newNote, title: e.target.value })}
                  placeholder="Enter note title"
                  required
                />
              </div>
              <div className="form-group">
                <label>Content</label>
                <textarea
                  value={newNote.content}
                  onChange={(e) => setNewNote({ ...newNote, content: e.target.value })}
                  placeholder="Enter note content"
                  required
                  rows="6"
                />
              </div>
              <button type="submit" className="btn btn-primary" style={{ width: '100%' }}>
                Add Note
              </button>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}

function EditNoteForm({ note, onSave, onCancel }) {
  const [title, setTitle] = useState(note.title);
  const [content, setContent] = useState(note.content);

  const handleSubmit = (e) => {
    e.preventDefault();
    onSave({ title, content });
  };

  return (
    <form onSubmit={handleSubmit}>
      <div className="form-group">
        <input
          type="text"
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          required
        />
      </div>
      <div className="form-group">
        <textarea
          value={content}
          onChange={(e) => setContent(e.target.value)}
          required
        />
      </div>
      <div className="note-actions">
        <button type="submit" className="btn btn-success">
          Save
        </button>
        <button type="button" onClick={onCancel} className="btn btn-warning">
          Cancel
        </button>
      </div>
    </form>
  );
}

export default App;
