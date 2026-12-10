'use strict';

const POSTS_KEY = 'kivolink_posts';
const CATEGORIES = { progress: 'Avance', question: 'Pregunta', research: 'Investigación', story: 'Experiencia' };

const SEED_POSTS = [
  { id: 'seed_1', authorId: 'seed', author: 'Equipo KivoLink', role: 'Equipo', category: 'progress',
    text: 'Mejoramos cómo el guante lee los dedos: ahora se ve más estable al mover la mano rápido. ¡Cuéntennos cómo les va con el ajuste!',
    createdAt: Date.now() - 1000 * 60 * 60 * 5, likes: ['seed_a', 'seed_b'], comments: [
      { id: 'c1', author: 'Lucía', text: 'Con el ajuste nuevo, el dedo índice responde mucho mejor.', createdAt: Date.now() - 1000 * 60 * 60 * 3 }] },
  { id: 'seed_2', authorId: 'seed', author: 'Mariana R.', role: 'Familiar', category: 'story',
    text: 'Mi hermano empezó a usar el prototipo en casa. Lo más lindo fue que su primera frase completa salió en menos de una semana de práctica. Gracias por pensar en el costo.',
    createdAt: Date.now() - 1000 * 60 * 60 * 26, likes: ['seed_a'], comments: [] },
  { id: 'seed_3', authorId: 'seed', author: 'Dr. Tomás V.', role: 'Investigación', category: 'research',
    text: '¿Alguien probó que el celular entienda las señas sin usar internet? Quiero comparar qué tan rápido responde.',
    createdAt: Date.now() - 1000 * 60 * 60 * 50, likes: [], comments: [] }
];

// Obtiene el apodo público guardado en dashboard.jsp / register.jsp
function getUserNickname(user) {
  if (!user) return '';
  if (user.nickname) return user.nickname.trim();
  try {
    const uname = (user.username || user.name || '').trim().toLowerCase();
    if (uname) {
      const val = localStorage.getItem('kivolink_nickname_' + uname);
      if (val && val.trim()) return val.trim();
    }
  } catch (e) {}
  return '';
}

// Obtiene la foto de perfil guardada por core.js / settings.js o desde la barra superior
function getUserAvatar(user) {
  if (user && user.avatar) return user.avatar;

  try {
    const keys = [
      'kivolink_avatar_' + (user?.email || ''),
      'kivolink_avatar_' + (user?.username || ''),
      'kivolink_avatar'
    ];
    for (const k of keys) {
      const val = localStorage.getItem(k);
      if (val && (val.startsWith('data:image') || val.startsWith('http') || val.startsWith('/'))) {
        return val;
      }
    }

    const rawUser = JSON.parse(localStorage.getItem('kivolink_user') || 'null');
    if (rawUser && rawUser.avatar) return rawUser.avatar;

    const users = JSON.parse(localStorage.getItem('kivolink_users') || '[]');
    if (Array.isArray(users) && user) {
      const found = users.find((u) =>
        (user.email && u.email && u.email.toLowerCase() === user.email.toLowerCase()) ||
        (user.username && u.username && u.username.toLowerCase() === user.username.toLowerCase())
      );
      if (found && found.avatar) return found.avatar;
    }
  } catch (e) {}

  const navImg = document.querySelector('#nav-user-slot img, #sidebar-avatar-box img');
  if (navImg && navImg.src) return navImg.src;

  return '';
}

// Dibuja un avatar con foto si existe, o con la inicial si no tiene foto
function createAvatarNode(name, avatarUrl, extraClass) {
  const box = el('span', 'avatar-sm' + (extraClass ? ' ' + extraClass : ''));
  if (avatarUrl) {
    const img = document.createElement('img');
    img.src = avatarUrl;
    img.alt = '';
    img.style.width = '100%';
    img.style.height = '100%';
    img.style.objectFit = 'cover';
    img.style.borderRadius = 'inherit';
    img.style.display = 'block';
    box.style.overflow = 'hidden';
    box.style.padding = '0';
    box.appendChild(img);
  } else {
    box.textContent = (name || 'U').charAt(0).toUpperCase();
  }
  return box;
}

// Verifica si un post o comentario pertenece al usuario activo de la sesión
function isOwner(item, user) {
  if (!item || !user) return false;
  if (item.authorEmail && user.email) {
    return item.authorEmail.trim().toLowerCase() === user.email.trim().toLowerCase();
  }
  if (item.author && user.username) {
    return item.author.trim().toLowerCase() === user.username.trim().toLowerCase();
  }
  return false;
}

// Muestra el cuadro de confirmación personalizado antes de eliminar una publicación o comentario
function confirmDeleteDialog(message) {
  return new Promise((resolve) => {
    const previousFocus = document.activeElement;

    const backdrop = el('div', 'kivo-confirm-backdrop');
    backdrop.style.position = 'fixed';
    backdrop.style.inset = '0';
    backdrop.style.zIndex = '9999';
    backdrop.style.display = 'flex';
    backdrop.style.alignItems = 'center';
    backdrop.style.justifyContent = 'center';
    backdrop.style.padding = '1rem';
    backdrop.style.background = 'rgba(5, 7, 12, 0.72)';
    backdrop.style.backdropFilter = 'blur(6px)';

    const card = el('div', 'kivo-confirm-card');
    card.setAttribute('role', 'dialog');
    card.setAttribute('aria-modal', 'true');
    card.setAttribute('aria-labelledby', 'kivo-confirm-title');
    card.style.width = '100%';
    card.style.maxWidth = '390px';
    card.style.padding = '1.5rem';
    card.style.borderRadius = '18px';
    card.style.background = 'var(--surface, #141822)';
    card.style.border = '1px solid var(--border, rgba(255,255,255,0.14))';
    card.style.boxShadow = '0 20px 50px rgba(0,0,0,0.55)';
    card.style.textAlign = 'center';

    const title = el('h3', '', message);
    title.id = 'kivo-confirm-title';
    title.style.margin = '0 0 0.5rem';
    title.style.fontSize = '1.1rem';
    title.style.fontWeight = '600';
    title.style.lineHeight = '1.4';
    title.style.color = 'var(--text, #f3f5f9)';

    const hint = el('p', '', 'Esta acción no se puede deshacer.');
    hint.style.margin = '0 0 1.35rem';
    hint.style.fontSize = '0.88rem';
    hint.style.opacity = '0.72';

    const btnRow = el('div');
    btnRow.style.display = 'flex';
    btnRow.style.gap = '0.65rem';
    btnRow.style.justifyContent = 'center';

    const cancelBtn = el('button', 'btn-soft', 'Cancelar');
    cancelBtn.type = 'button';
    cancelBtn.style.flex = '1';
    cancelBtn.style.padding = '0.65rem 1rem';
    cancelBtn.style.justifyContent = 'center';

    const confirmBtn = el('button', 'btn-soft is-danger', 'Eliminar');
    confirmBtn.type = 'button';
    confirmBtn.style.flex = '1';
    confirmBtn.style.padding = '0.65rem 1rem';
    confirmBtn.style.justifyContent = 'center';
    confirmBtn.style.fontWeight = '600';

    btnRow.append(cancelBtn, confirmBtn);
    card.append(title, hint, btnRow);
    backdrop.appendChild(card);
    document.body.appendChild(backdrop);

    function cleanup(result) {
      document.removeEventListener('keydown', onKeyDown);
      backdrop.remove();
      if (previousFocus && typeof previousFocus.focus === 'function') {
        previousFocus.focus();
      }
      resolve(result);
    }

    function onKeyDown(ev) {
      if (ev.key === 'Escape') {
        ev.preventDefault();
        cleanup(false);
      }
    }

    cancelBtn.addEventListener('click', () => cleanup(false));
    confirmBtn.addEventListener('click', () => cleanup(true));
    backdrop.addEventListener('click', (ev) => {
      if (ev.target === backdrop) cleanup(false);
    });
    document.addEventListener('keydown', onKeyDown);

    cancelBtn.focus();
  });
}

const PostsService = {
  _read() {
    try {
      const raw = JSON.parse(localStorage.getItem(POSTS_KEY));
      if (Array.isArray(raw)) return raw;
    } catch (e) {}
    return SEED_POSTS.map((p) => JSON.parse(JSON.stringify(p)));
  },
  _write(posts) { try { localStorage.setItem(POSTS_KEY, JSON.stringify(posts)); } catch (e) {} },

  syncUserProfile(user) {
    if (!user) return;
    const posts = this._read();
    const currentNick = getUserNickname(user);
    let changed = false;

    posts.forEach((p) => {
      if (isOwner(p, user)) {
        if (user.avatar && p.authorAvatar !== user.avatar) {
          p.authorAvatar = user.avatar;
          changed = true;
        }
        if ((p.authorNickname || '') !== currentNick) {
          p.authorNickname = currentNick;
          changed = true;
        }
        if (!p.authorEmail && user.email) {
          p.authorEmail = user.email;
          changed = true;
        }
      }
      if (Array.isArray(p.comments)) {
        p.comments.forEach((c) => {
          if (isOwner(c, user)) {
            if (user.avatar && c.authorAvatar !== user.avatar) {
              c.authorAvatar = user.avatar;
              changed = true;
            }
            if ((c.authorNickname || '') !== currentNick) {
              c.authorNickname = currentNick;
              changed = true;
            }
            if (!c.authorEmail && user.email) {
              c.authorEmail = user.email;
              changed = true;
            }
          }
        });
      }
    });
    if (changed) this._write(posts);
  },

  async list() { return this._read().sort((a, b) => b.createdAt - a.createdAt); },
  async create(user, data) {
    const posts = this._read();
    const avatar = getUserAvatar(user);
    const nickname = getUserNickname(user);
    posts.push({
      id: 'p_' + Date.now(),
      authorId: user.id,
      authorEmail: user.email || '',
      author: user.username,
      authorNickname: nickname,
      authorAvatar: avatar,
      role: 'Comunidad',
      category: data.category,
      text: data.text.trim(),
      createdAt: Date.now(),
      edited: false,
      likes: [],
      comments: []
    });
    this._write(posts);
  },
  async editPost(id, user, newText, newCategory) {
    const clean = (newText || '').trim();
    if (!clean) return false;
    const posts = this._read();
    const post = posts.find((p) => p.id === id);
    if (!isOwner(post, user)) return false;
    post.text = clean;
    if (newCategory && CATEGORIES[newCategory]) post.category = newCategory;
    post.edited = true;
    post.createdAt = Date.now();
    this._write(posts);
    return true;
  },
  async toggleLike(id, userId) {
    const posts = this._read();
    const post = posts.find((p) => p.id === id);
    if (!post) return;
    const i = post.likes.indexOf(userId);
    if (i === -1) post.likes.push(userId); else post.likes.splice(i, 1);
    this._write(posts);
  },
  async addComment(id, user, text) {
    const posts = this._read();
    const post = posts.find((p) => p.id === id);
    if (!post) return;
    const avatar = getUserAvatar(user);
    const nickname = getUserNickname(user);
    post.comments.push({
      id: 'c_' + Date.now(),
      authorEmail: user.email || '',
      author: user.username,
      authorNickname: nickname,
      authorAvatar: avatar,
      text: text.trim(),
      createdAt: Date.now(),
      edited: false
    });
    this._write(posts);
  },
  async editComment(postId, commentId, user, newText) {
    const clean = (newText || '').trim();
    if (!clean) return false;
    const posts = this._read();
    const post = posts.find((p) => p.id === postId);
    if (!post) return false;
    const comment = post.comments.find((c) => c.id === commentId);
    if (!isOwner(comment, user)) return false;
    comment.text = clean;
    comment.edited = true;
    comment.createdAt = Date.now();
    this._write(posts);
    return true;
  },
  async removeComment(postId, commentId, user) {
    const posts = this._read();
    const post = posts.find((p) => p.id === postId);
    if (!post) return false;
    const comment = post.comments.find((c) => c.id === commentId);
    if (!isOwner(comment, user)) return false;
    post.comments = post.comments.filter((c) => c.id !== commentId);
    this._write(posts);
    return true;
  },
  async remove(id, user) {
    const posts = this._read();
    const target = posts.find((p) => p.id === id);
    if (!isOwner(target, user)) return false;
    this._write(posts.filter((p) => p.id !== id));
    return true;
  }
};

function timeAgo(timestamp) {
  const minutes = Math.floor((Date.now() - timestamp) / 60000);
  if (minutes < 1) return 'justo ahora';
  if (minutes < 60) return 'hace ' + minutes + ' min';
  const hours = Math.floor(minutes / 60);
  if (hours < 24) return 'hace ' + hours + ' h';
  return 'hace ' + Math.floor(hours / 24) + ' d';
}

function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

let currentUser = null;
let activeFilter = 'all';

function closeAllMenus() {
  document.querySelectorAll('.kivo-dropdown-menu').forEach((menu) => {
    menu.hidden = true;
  });
  document.querySelectorAll('[data-action="toggle-post-menu"], [data-action="toggle-comment-menu"]').forEach((btn) => {
    btn.setAttribute('aria-expanded', 'false');
  });
}

// Crea el botón de 3 puntitos (⋮) con menú desplegable Editar / Eliminar
function createOptionsMenu(editAction, deleteAction, ariaLabel, extraDataset) {
  const menuWrap = el('div', 'kivo-menu-wrap');
  menuWrap.style.position = 'relative';

  const dotsBtn = el('button', 'btn-soft', '⋮');
  dotsBtn.type = 'button';
  dotsBtn.dataset.action = extraDataset && extraDataset.toggleAction ? extraDataset.toggleAction : 'toggle-comment-menu';
  dotsBtn.setAttribute('aria-expanded', 'false');
  dotsBtn.setAttribute('aria-label', ariaLabel);
  dotsBtn.style.minWidth = '34px';
  dotsBtn.style.padding = '0.3rem 0.55rem';
  dotsBtn.style.fontSize = '1.1rem';
  dotsBtn.style.lineHeight = '1';

  const dropdown = el('div', 'kivo-dropdown-menu');
  dropdown.hidden = true;
  dropdown.style.position = 'absolute';
  dropdown.style.right = '0';
  dropdown.style.top = 'calc(100% + 6px)';
  dropdown.style.zIndex = '30';
  dropdown.style.minWidth = '135px';
  dropdown.style.padding = '0.35rem';
  dropdown.style.borderRadius = '12px';
  dropdown.style.background = 'var(--surface, #161b26)';
  dropdown.style.border = '1px solid var(--border, rgba(255,255,255,0.14))';
  dropdown.style.boxShadow = '0 10px 25px rgba(0,0,0,0.45)';
  dropdown.style.display = 'flex';
  dropdown.style.flexDirection = 'column';
  dropdown.style.gap = '0.25rem';

  const editBtn = el('button', 'btn-soft', 'Editar');
  editBtn.type = 'button';
  editBtn.dataset.action = editAction;
  if (extraDataset && extraDataset.commentId) editBtn.dataset.commentId = extraDataset.commentId;
  editBtn.style.width = '100%';
  editBtn.style.justifyContent = 'flex-start';
  editBtn.style.textAlign = 'left';

  const delBtn = el('button', 'btn-soft is-danger', 'Eliminar');
  delBtn.type = 'button';
  delBtn.dataset.action = deleteAction;
  if (extraDataset && extraDataset.commentId) delBtn.dataset.commentId = extraDataset.commentId;
  delBtn.style.width = '100%';
  delBtn.style.justifyContent = 'flex-start';
  delBtn.style.textAlign = 'left';

  dropdown.append(editBtn, delBtn);
  menuWrap.append(dotsBtn, dropdown);
  return menuWrap;
}

function buildPost(post) {
  const li = el('li', 'post-card');
  li.dataset.id = post.id;

  let postAvatar = isOwner(post, currentUser)
    ? (getUserAvatar(currentUser) || post.authorAvatar || '')
    : (post.authorAvatar || '');

  if (!postAvatar && Array.isArray(post.comments)) {
    const sameAuthorComment = post.comments.find(
      (c) => c.authorAvatar && c.author && c.author.trim().toLowerCase() === post.author.trim().toLowerCase()
    );
    if (sameAuthorComment) postAvatar = sameAuthorComment.authorAvatar;
  }

  const postNick = isOwner(post, currentUser)
    ? (getUserNickname(currentUser) || post.authorNickname || '')
    : (post.authorNickname || getUserNickname({ username: post.author }) || '');

  const cleanUser = (post.author || 'usuario').trim();
  const displayMainName = postNick || cleanUser;

  const head = el('div', 'post-head');
  head.appendChild(createAvatarNode(displayMainName, postAvatar));

  const who = el('div');
  who.style.flex = '1';
  const authorEl = el('p', 'post-author', displayMainName);
  const handleEl = el('p', 'post-meta', '@' + cleanUser);
  handleEl.style.fontSize = '0.78rem';
  handleEl.style.opacity = '0.75';
  handleEl.style.marginTop = '1px';

  const metaLine = el('p', 'post-meta');
  metaLine.style.marginTop = '2px';
  metaLine.textContent = post.role + ' · ' + timeAgo(post.createdAt);
  if (post.edited) {
    const editedTag = el('span', '', ' (editado)');
    editedTag.style.fontStyle = 'italic';
    metaLine.appendChild(editedTag);
  }

  who.append(authorEl, handleEl, metaLine);

  const headRight = el('div', 'post-head-right');
  headRight.style.display = 'flex';
  headRight.style.alignItems = 'center';
  headRight.style.gap = '0.5rem';
  headRight.style.marginLeft = 'auto';

  headRight.appendChild(el('span', 'pill pill-accent', CATEGORIES[post.category] || 'Publicación'));

  if (isOwner(post, currentUser)) {
    headRight.appendChild(
      createOptionsMenu('start-edit-post', 'delete', 'Opciones de la publicación', { toggleAction: 'toggle-post-menu' })
    );
  }

  head.append(who, headRight);

  const body = el('p', 'post-body', post.text);

  const liked = post.likes.includes(currentUser.id);
  const actions = el('div', 'post-actions');
  const likeBtn = el('button', 'btn-soft', (liked ? '♥ ' : '♡ ') + post.likes.length);
  likeBtn.type = 'button';
  likeBtn.dataset.action = 'like';
  likeBtn.setAttribute('aria-pressed', String(liked));
  likeBtn.setAttribute('aria-label', 'Me gusta. Total: ' + post.likes.length);

  const commentBtn = el('button', 'btn-soft', '💬 ' + post.comments.length);
  commentBtn.type = 'button';
  commentBtn.dataset.action = 'toggle-comments';
  commentBtn.setAttribute('aria-expanded', 'false');
  commentBtn.setAttribute('aria-label', 'Comentarios: ' + post.comments.length);
  actions.append(likeBtn, commentBtn);

  const comments = el('div', 'comments');
  comments.hidden = true;
  post.comments.forEach((c) => {
    const row = el('div', 'comment');
    row.dataset.commentId = c.id;
    row.style.position = 'relative';

    const commentAvatar = isOwner(c, currentUser)
      ? (getUserAvatar(currentUser) || c.authorAvatar || '')
      : (c.authorAvatar || '');

    const commentNick = isOwner(c, currentUser)
      ? (getUserNickname(currentUser) || c.authorNickname || '')
      : (c.authorNickname || getUserNickname({ username: c.author }) || '');

    const cCleanUser = (c.author || 'usuario').trim();
    const cMainName = commentNick || cCleanUser;

    row.appendChild(createAvatarNode(cMainName, commentAvatar, 'tone-gray'));
    const col = el('div');
    col.style.flex = '1';

    const commentHead = el('div');
    commentHead.style.display = 'flex';
    commentHead.style.alignItems = 'baseline';
    commentHead.style.flexWrap = 'wrap';
    commentHead.style.gap = '0.45rem';

    const nameNode = el('p', 'comment-name', cMainName);
    const timeText = c.createdAt ? '· ' + timeAgo(c.createdAt) : '';
    const timeNode = el('span', 'post-meta', timeText);
    commentHead.append(nameNode, timeNode);

    if (c.edited) {
      const editedNode = el('span', 'post-meta', '(editado)');
      editedNode.style.fontStyle = 'italic';
      commentHead.appendChild(editedNode);
    }

    const cHandleNode = el('p', 'post-meta', '@' + cCleanUser);
    cHandleNode.style.fontSize = '0.75rem';
    cHandleNode.style.opacity = '0.72';
    cHandleNode.style.margin = '1px 0 4px';

    const textNode = el('p', 'comment-text', c.text);
    col.append(commentHead, cHandleNode, textNode);
    row.appendChild(col);

    if (isOwner(c, currentUser)) {
      const menuWrap = createOptionsMenu('start-edit-comment', 'delete-comment', 'Opciones del comentario', {
        toggleAction: 'toggle-comment-menu',
        commentId: c.id
      });
      menuWrap.style.marginLeft = 'auto';
      row.appendChild(menuWrap);
    }

    comments.appendChild(row);
  });

  const form = el('form', 'comment-form');
  form.dataset.action = 'comment';
  form.method = 'POST';
  form.setAttribute('action', '#');

  const postIdField = document.createElement('input');
  postIdField.type = 'hidden';
  postIdField.name = 'post_id';
  postIdField.value = post.id;

  const input = document.createElement('input');
  input.type = 'text';
  input.name = 'comment_text';
  input.required = true;
  input.maxLength = 300;
  input.placeholder = 'Escribe un comentario…';
  input.setAttribute('aria-label', 'Escribe un comentario');
  input.setAttribute('aria-required', 'true');
  input.autocomplete = 'off';

  const send = el('button', 'btn-soft', 'Enviar');
  send.type = 'submit';
  form.append(postIdField, input, send);
  comments.appendChild(form);

  li.append(head, body, actions, comments);
  return li;
}

async function renderFeed(announce) {
  const feed = $('feed');
  const posts = (await PostsService.list()).filter((p) => activeFilter === 'all' || p.category === activeFilter);
  feed.replaceChildren();
  if (!posts.length) {
    const empty = el('li', 'empty-state', 'Aún no hay publicaciones en esta categoría. ¡Sé la primera persona en compartir algo!');
    feed.appendChild(empty);
  }
  posts.forEach((post) => feed.appendChild(buildPost(post)));
  if (announce) $('feed-status').textContent = announce;
}

document.addEventListener('DOMContentLoaded', async () => {
  const authUser = await requireAuth();
  if (!authUser) return;

  const sessionUser = window.KIVOLINK_USER || {};
  const realName = sessionUser.name || authUser.username;
  const realEmail = sessionUser.email || authUser.email || '';
  const realNickname = getUserNickname({ username: realName, email: realEmail });

  currentUser = {
    ...authUser,
    id: realEmail || realName,
    username: realName,
    nickname: realNickname,
    email: realEmail,
    avatar: getUserAvatar({ ...authUser, username: realName, email: realEmail })
  };

  PostsService.syncUserProfile(currentUser);

  const composerAvatar = $('composer-avatar');
  if (currentUser.avatar) {
    composerAvatar.textContent = '';
    composerAvatar.style.overflow = 'hidden';
    composerAvatar.style.padding = '0';
    const img = document.createElement('img');
    img.src = currentUser.avatar;
    img.alt = '';
    img.style.width = '100%';
    img.style.height = '100%';
    img.style.objectFit = 'cover';
    img.style.borderRadius = 'inherit';
    img.style.display = 'block';
    composerAvatar.appendChild(img);
  } else {
    composerAvatar.textContent = (realNickname || currentUser.username).charAt(0).toUpperCase();
  }

  const text = $('post-text');
  const count = $('post-count');
  text.addEventListener('input', () => { count.textContent = text.value.length + ' / 500'; });

  $('composer-form').addEventListener('submit', async (event) => {
    event.preventDefault();
    const form = event.currentTarget;
    if (!form.checkValidity()) { form.reportValidity(); return; }
    await PostsService.create(currentUser, { text: text.value, category: form.elements.post_category.value });
    form.reset();
    count.textContent = '0 / 500';
    await renderFeed('Publicación enviada.');
    showToast('Publicación enviada a la comunidad.', 'success');
  });

  document.querySelectorAll('[data-filter]').forEach((btn) => {
    btn.addEventListener('click', async () => {
      activeFilter = btn.dataset.filter;
      document.querySelectorAll('[data-filter]').forEach((b) => b.setAttribute('aria-pressed', String(b === btn)));
      await renderFeed('Mostrando: ' + btn.textContent);
    });
  });

  document.addEventListener('click', (event) => {
    if (!event.target.closest('.kivo-menu-wrap')) {
      closeAllMenus();
    }
  });

  const feed = $('feed');
  feed.addEventListener('click', async (event) => {
    const button = event.target.closest('button[data-action]');
    if (!button) return;
    const card = button.closest('.post-card');
    const id = card.dataset.id;
    const action = button.dataset.action;

    if (action === 'like') {
      await PostsService.toggleLike(id, currentUser.id);
      await renderFeed();
    }

    if (action === 'toggle-post-menu' || action === 'toggle-comment-menu') {
      const wrap = button.closest('.kivo-menu-wrap');
      const dropdown = wrap.querySelector('.kivo-dropdown-menu');
      const wasHidden = dropdown.hidden;
      closeAllMenus();
      dropdown.hidden = !wasHidden;
      button.setAttribute('aria-expanded', String(!dropdown.hidden));
    }

    if (action === 'start-edit-post') {
      closeAllMenus();
      const bodyEl = card.querySelector('.post-body');
      if (!bodyEl || card.querySelector('.post-edit-form')) return;

      const postsList = await PostsService.list();
      const postData = postsList.find((p) => p.id === id);
      const currentText = bodyEl.textContent;
      const currentCat = postData ? postData.category : 'progress';

      bodyEl.hidden = true;

      const editForm = el('form', 'post-edit-form');
      editForm.style.display = 'flex';
      editForm.style.flexDirection = 'column';
      editForm.style.gap = '0.55rem';
      editForm.style.margin = '0.6rem 0';

      const textarea = document.createElement('textarea');
      textarea.value = currentText;
      textarea.required = true;
      textarea.maxLength = 500;
      textarea.rows = 3;
      textarea.style.width = '100%';
      textarea.style.resize = 'vertical';
      textarea.setAttribute('aria-label', 'Editar publicación');

      const bottomRow = el('div');
      bottomRow.style.display = 'flex';
      bottomRow.style.gap = '0.5rem';
      bottomRow.style.flexWrap = 'wrap';
      bottomRow.style.alignItems = 'center';

      const catSelect = document.createElement('select');
      catSelect.setAttribute('aria-label', 'Categoría de la publicación');
      Object.keys(CATEGORIES).forEach((key) => {
        const opt = document.createElement('option');
        opt.value = key;
        opt.textContent = CATEGORIES[key];
        if (key === currentCat) opt.selected = true;
        catSelect.appendChild(opt);
      });

      const saveBtn = el('button', 'btn-soft', 'Guardar');
      saveBtn.type = 'submit';

      const cancelBtn = el('button', 'btn-soft', 'Cancelar');
      cancelBtn.type = 'button';
      cancelBtn.dataset.action = 'cancel-edit-post';

      bottomRow.append(catSelect, saveBtn, cancelBtn);
      editForm.append(textarea, bottomRow);
      bodyEl.after(editForm);
      textarea.focus();
      textarea.setSelectionRange(textarea.value.length, textarea.value.length);

      editForm.addEventListener('submit', async (ev) => {
        ev.preventDefault();
        const updated = await PostsService.editPost(id, currentUser, textarea.value, catSelect.value);
        if (updated) {
          await renderFeed('Publicación editada.');
          showToast('Publicación editada.', 'success');
        }
      });
    }

    if (action === 'cancel-edit-post') {
      const editForm = card.querySelector('.post-edit-form');
      const bodyEl = card.querySelector('.post-body');
      if (editForm) editForm.remove();
      if (bodyEl) bodyEl.hidden = false;
    }

    if (action === 'delete') {
      closeAllMenus();
      const confirmed = await confirmDeleteDialog('¿Estás seguro que querés eliminar esta publicación?');
      if (!confirmed) return;

      const deleted = await PostsService.remove(id, currentUser);
      if (deleted) {
        await renderFeed('Publicación eliminada.');
        showToast('Publicación eliminada.', 'success');
      }
    }

    if (action === 'start-edit-comment') {
      closeAllMenus();
      const row = button.closest('.comment');
      const commentId = button.dataset.commentId;
      const textEl = row.querySelector('.comment-text');
      if (!textEl || row.querySelector('.comment-edit-form')) return;

      const currentText = textEl.textContent;
      textEl.hidden = true;

      const editForm = el('form', 'comment-edit-form');
      editForm.style.display = 'flex';
      editForm.style.gap = '0.45rem';
      editForm.style.marginTop = '0.35rem';
      editForm.style.flexWrap = 'wrap';

      const editInput = document.createElement('input');
      editInput.type = 'text';
      editInput.value = currentText;
      editInput.required = true;
      editInput.maxLength = 300;
      editInput.style.flex = '1';
      editInput.style.minWidth = '180px';
      editInput.setAttribute('aria-label', 'Editar comentario');

      const saveBtn = el('button', 'btn-soft', 'Guardar');
      saveBtn.type = 'submit';

      const cancelBtn = el('button', 'btn-soft', 'Cancelar');
      cancelBtn.type = 'button';
      cancelBtn.dataset.action = 'cancel-edit-comment';

      editForm.append(editInput, saveBtn, cancelBtn);
      textEl.after(editForm);
      editInput.focus();
      editInput.setSelectionRange(editInput.value.length, editInput.value.length);

      editForm.addEventListener('submit', async (ev) => {
        ev.preventDefault();
        const updated = await PostsService.editComment(id, commentId, currentUser, editInput.value);
        if (updated) {
          await renderFeed('Comentario editado.');
          const again = feed.querySelector('[data-id="' + id + '"]');
          if (again) {
            again.querySelector('.comments').hidden = false;
            again.querySelector('[data-action="toggle-comments"]').setAttribute('aria-expanded', 'true');
          }
          showToast('Comentario editado.', 'success');
        }
      });
    }

    if (action === 'cancel-edit-comment') {
      const row = button.closest('.comment');
      const editForm = row.querySelector('.comment-edit-form');
      const textEl = row.querySelector('.comment-text');
      if (editForm) editForm.remove();
      if (textEl) textEl.hidden = false;
    }

    if (action === 'delete-comment') {
      closeAllMenus();
      const commentId = button.dataset.commentId;
      const confirmed = await confirmDeleteDialog('¿Estás seguro que querés eliminar este comentario?');
      if (!confirmed) return;

      const deleted = await PostsService.removeComment(id, commentId, currentUser);
      if (deleted) {
        await renderFeed('Comentario eliminado.');
        const again = feed.querySelector('[data-id="' + id + '"]');
        if (again) {
          again.querySelector('.comments').hidden = false;
          again.querySelector('[data-action="toggle-comments"]').setAttribute('aria-expanded', 'true');
        }
        showToast('Comentario eliminado.', 'success');
      }
    }

    if (action === 'toggle-comments') {
      const box = card.querySelector('.comments');
      box.hidden = !box.hidden;
      button.setAttribute('aria-expanded', String(!box.hidden));
      if (!box.hidden) box.querySelector('input').focus();
    }
  });

  feed.addEventListener('submit', async (event) => {
    event.preventDefault();
    const form = event.target.closest('form[data-action="comment"]');
    if (!form) return;
    const value = form.elements.comment_text.value;
    if (!value.trim()) return;
    const id = form.closest('.post-card').dataset.id;
    await PostsService.addComment(id, currentUser, value);
    await renderFeed('Comentario añadido.');
    const again = feed.querySelector('[data-id="' + id + '"]');
    if (again) {
      again.querySelector('.comments').hidden = false;
      again.querySelector('[data-action="toggle-comments"]').setAttribute('aria-expanded', 'true');
    }
  });

  await renderFeed();
});