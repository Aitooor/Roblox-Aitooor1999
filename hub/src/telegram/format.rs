use serde_json::{json, Value};
use uuid::Uuid;

use crate::domain::models::{Claim, Handoff, IdeaVote, Message, MessageKind, Task, TaskStatus};

/// Convert arbitrary task title into an ASCII slug for `feat/<slug>`.
pub fn slugify(text: &str) -> String {
    let mut out = String::new();
    let mut prev_dash = false;

    for ch in text.chars() {
        let mapped = match ch {
            'á' | 'à' | 'ä' | 'â' | 'Á' | 'À' | 'Ä' | 'Â' => 'a',
            'é' | 'è' | 'ë' | 'ê' | 'É' | 'È' | 'Ë' | 'Ê' => 'e',
            'í' | 'ì' | 'ï' | 'î' | 'Í' | 'Ì' | 'Ï' | 'Î' => 'i',
            'ó' | 'ò' | 'ö' | 'ô' | 'Ó' | 'Ò' | 'Ö' | 'Ô' => 'o',
            'ú' | 'ù' | 'ü' | 'û' | 'Ú' | 'Ù' | 'Ü' | 'Û' => 'u',
            'ñ' | 'Ñ' => 'n',
            c if c.is_ascii_alphanumeric() => c.to_ascii_lowercase(),
            _ => '-',
        };

        if mapped == '-' {
            if !prev_dash && !out.is_empty() {
                out.push('-');
                prev_dash = true;
            }
        } else {
            out.push(mapped);
            prev_dash = false;
        }

        if out.len() >= 40 {
            break;
        }
    }

    let trimmed = out.trim_matches('-').to_string();
    if trimmed.is_empty() {
        "tarea".to_string()
    } else {
        trimmed
    }
}

pub fn suggested_branch(title: &str) -> String {
    format!("feat/{}", slugify(title))
}

pub fn format_votes(votes: &[IdeaVote]) -> String {
    let aitor = votes
        .iter()
        .any(|v| v.vote > 0 && v.voter.eq_ignore_ascii_case("aitor"));
    let aldo = votes
        .iter()
        .any(|v| v.vote > 0 && v.voter.eq_ignore_ascii_case("aldo"));

    match (aitor, aldo) {
        (false, false) => "Sin votos".to_string(),
        (true, false) => "👍 Solo Aitor".to_string(),
        (false, true) => "👍 Solo Aldo".to_string(),
        (true, true) => "🔥 ¡A los dos les gusta!".to_string(),
    }
}

pub fn format_idea_message(seq: i64, author: &str, body: &str, votes: &[IdeaVote]) -> String {
    format!(
        "💡 Idea #{seq} (de {author})\n{body}\n\nVotos: {}",
        format_votes(votes)
    )
}

pub fn idea_keyboard(seq: i64) -> Value {
    json!({
        "inline_keyboard": [
            [
                { "text": "👍 Aitor", "callback_data": format!("vote:{seq}:aitor") },
                { "text": "👍 Aldo", "callback_data": format!("vote:{seq}:aldo") }
            ],
            [
                { "text": "🚀 Pasar a Crear", "callback_data": format!("idea:promote:{seq}") }
            ]
        ]
    })
}

pub fn format_task_created(task: &Task) -> String {
    let branch = task.branch.as_deref().unwrap_or("-");
    let owner = task.owner.as_deref().unwrap_or("sin asignar");
    format!(
        "🛠️ Tarea creada: {}\nEstado: {} | Owner: {owner}\nRama sugerida: {branch}\nID: {}",
        task.title,
        status_label(task.status),
        short_id(task.id)
    )
}

pub fn format_task_updated(task: &Task, note: Option<&str>) -> String {
    let branch = task.branch.as_deref().unwrap_or("-");
    let owner = task.owner.as_deref().unwrap_or("sin asignar");
    let mut text = format!(
        "🛠️ Tarea: {}\nEstado: {} | Owner: {owner}\nRama: {branch}\nID: {}",
        task.title,
        status_label(task.status),
        short_id(task.id)
    );
    if let Some(extra) = note {
        text.push_str(&format!("\n{extra}"));
    }
    text
}

pub fn task_keyboard(task_id: Uuid) -> Value {
    json!({
        "inline_keyboard": [
            [
                { "text": "👤 Aitor", "callback_data": format!("task:assign:{task_id}:aitor") },
                { "text": "👤 Aldo", "callback_data": format!("task:assign:{task_id}:aldo") }
            ],
            [
                { "text": "✅ Hecha", "callback_data": format!("task:status:{task_id}:done") },
                { "text": "❌ Cancelar", "callback_data": format!("task:cancel:{task_id}") }
            ]
        ]
    })
}

pub fn panel_keyboard() -> Value {
    json!({
        "inline_keyboard": [
            [
                { "text": "📋 Tareas", "callback_data": "panel:tasks" },
                { "text": "💡 Ideas", "callback_data": "panel:ideas" },
                { "text": "💬 Board", "callback_data": "panel:board" }
            ],
            [
                { "text": "🔒 Locks", "callback_data": "panel:locks" },
                { "text": "🧠 Handoff", "callback_data": "panel:handoff" },
                { "text": "➕ Nueva tarea", "callback_data": "panel:new_task" }
            ]
        ]
    })
}

pub fn format_panel_overview() -> String {
    "🎛️ Panel de Control — Roblox Swarm Hub\nElige una vista con los botones de abajo:".to_string()
}

pub fn format_panel_tasks(tasks: &[Task]) -> String {
    let active: Vec<&Task> = tasks
        .iter()
        .filter(|t| t.status != TaskStatus::Done)
        .collect();
    if active.is_empty() {
        return "📋 Tareas activas\nNo hay tareas pendientes ahora mismo.".to_string();
    }

    let mut lines = vec![format!("📋 Tareas activas ({}):", active.len())];
    for t in active.iter().take(12) {
        let owner = t.owner.as_deref().unwrap_or("-");
        let branch = t.branch.as_deref().unwrap_or("-");
        lines.push(format!(
            "• [{}] {} ({owner}, {branch})",
            status_label(t.status),
            t.title
        ));
    }
    if active.len() > 12 {
        lines.push(format!("… y {} más.", active.len() - 12));
    }
    lines.join("\n")
}

pub fn format_panel_ideas(messages: &[Message]) -> String {
    let ideas: Vec<&Message> = messages
        .iter()
        .filter(|m| m.kind == MessageKind::Idea)
        .collect();
    if ideas.is_empty() {
        return "💡 Ideas recientes\nTodavía no hay ideas guardadas. Escribe en Pensar Ideas para añadir una.".to_string();
    }

    let mut lines = vec![format!("💡 Ideas recientes ({}):", ideas.len())];
    for m in ideas.iter().rev().take(10) {
        lines.push(format!(
            "• #{} ({}): {}",
            m.seq,
            m.author,
            truncate(&m.body, 80)
        ));
    }
    lines.join("\n")
}

pub fn format_panel_board(messages: &[Message]) -> String {
    if messages.is_empty() {
        return "💬 Swarm Board\nEl board está vacío.".to_string();
    }

    let mut lines = vec!["💬 Últimos mensajes del Board:".to_string()];
    for m in messages.iter().rev().take(10) {
        lines.push(format!(
            "• #{} [{}] {}: {}",
            m.seq,
            m.kind.as_str(),
            m.author,
            truncate(&m.body, 80)
        ));
    }
    lines.join("\n")
}

pub fn format_panel_locks(claims: &[Claim]) -> String {
    if claims.is_empty() {
        return "🔒 Locks activos\nNo hay archivos bloqueados ahora mismo.".to_string();
    }

    let mut lines = vec![format!("🔒 Locks activos ({}):", claims.len())];
    for c in claims.iter().take(12) {
        lines.push(format!(
            "• {} -> {} ({})",
            c.path_pattern, c.owner, c.reason
        ));
    }
    lines.join("\n")
}

pub fn format_panel_handoff(handoff: Option<&Handoff>) -> String {
    format_handoff(handoff)
}

pub fn format_panel_new_task_hint() -> String {
    "➕ Nueva tarea\nEscribe directamente en el tema «Crear» el título de la tarea y se creará automáticamente con botones de asignación.".to_string()
}

pub fn format_ahora(tasks: &[Task], claims: &[Claim], messages: &[Message]) -> String {
    let active_tasks: Vec<&Task> = tasks
        .iter()
        .filter(|t| t.status != TaskStatus::Done)
        .collect();
    let blocked_tasks: Vec<&Task> = tasks
        .iter()
        .filter(|t| t.status == TaskStatus::Blocked)
        .collect();
    let blocked_msgs: Vec<&Message> = messages
        .iter()
        .filter(|m| m.kind == MessageKind::Blocked || m.body.contains("[blocked]"))
        .collect();

    let mut lines = vec!["⚡ Estado ahora".to_string()];

    lines.push(format!("\n📋 Tareas activas ({}):", active_tasks.len()));
    if active_tasks.is_empty() {
        lines.push("• Ninguna".to_string());
    } else {
        for t in active_tasks.iter().take(8) {
            let owner = t.owner.as_deref().unwrap_or("-");
            lines.push(format!(
                "• [{}] {} ({owner})",
                status_label(t.status),
                t.title
            ));
        }
    }

    lines.push(format!("\n🔒 Locks ({}):", claims.len()));
    if claims.is_empty() {
        lines.push("• Ninguno".to_string());
    } else {
        for c in claims.iter().take(8) {
            lines.push(format!("• {} -> {}", c.path_pattern, c.owner));
        }
    }

    let total_blocked = blocked_tasks.len() + blocked_msgs.len();
    lines.push(format!("\n⛔ Bloqueos ({total_blocked}):"));
    if total_blocked == 0 {
        lines.push("• Sin bloqueos".to_string());
    } else {
        for t in blocked_tasks.iter().take(4) {
            lines.push(format!("• Tarea: {}", t.title));
        }
        for m in blocked_msgs.iter().rev().take(4) {
            lines.push(format!(
                "• #{} ({}): {}",
                m.seq,
                m.author,
                truncate(&m.body, 70)
            ));
        }
    }

    lines.join("\n")
}

pub fn format_handoff(handoff: Option<&Handoff>) -> String {
    let Some(h) = handoff else {
        return "🧠 Handoff\nTodavía no hay ningún handoff guardado.".to_string();
    };

    let branch = h.branch.as_deref().unwrap_or("-");
    format!(
        "🧠 Último Handoff (de {} / {}, rama {branch})\n\nResumen:\n{}\n\nSiguientes pasos:\n{}\n\nPrompt para retomar:\n{}",
        h.author, h.client_ai, h.summary, h.next_steps, h.resume_prompt
    )
}

pub fn format_alert_message(msg: &Message) -> String {
    format!(
        "📣 Alerta [{}] #{} de {} ({}):\n{}\n\n(Responde a este mensaje para contestar al board)",
        msg.kind.as_str(),
        msg.seq,
        msg.author,
        msg.client_ai,
        msg.body
    )
}

pub fn format_task_event(task: &Task) -> String {
    let owner = task.owner.as_deref().unwrap_or("sin asignar");
    let branch = task.branch.as_deref().unwrap_or("-");
    let pr = task.pr_url.as_deref().unwrap_or("-");
    format!(
        "📌 Tarea [{}]: {}\nOwner: {owner} | Rama: {branch} | PR: {pr}",
        status_label(task.status),
        task.title
    )
}

pub fn format_claim_acquired(claim: &Claim) -> String {
    format!(
        "🔒 Lock adquirido: {} por {} ({})",
        claim.path_pattern, claim.owner, claim.reason
    )
}

pub fn format_claim_released(id: Uuid, actor: &str) -> String {
    format!("🔓 Lock liberado ({}) por {}", short_id(id), actor)
}

pub fn format_handoff_event(handoff: &Handoff) -> String {
    format!(
        "🧠 Nuevo handoff guardado por {} ({}):\n{}",
        handoff.author,
        handoff.client_ai,
        truncate(&handoff.summary, 180)
    )
}

fn status_label(status: TaskStatus) -> &'static str {
    match status {
        TaskStatus::Todo => "Pendiente",
        TaskStatus::Doing => "En curso",
        TaskStatus::Review => "Revisión",
        TaskStatus::Blocked => "Bloqueada",
        TaskStatus::Done => "Hecha",
    }
}

fn short_id(id: Uuid) -> String {
    let s = id.to_string();
    s.chars().take(8).collect()
}

fn truncate(s: &str, max_chars: usize) -> String {
    let mut out = String::new();
    for (idx, ch) in s.chars().enumerate() {
        if idx >= max_chars {
            out.push('…');
            break;
        }
        out.push(ch);
    }
    out
}
