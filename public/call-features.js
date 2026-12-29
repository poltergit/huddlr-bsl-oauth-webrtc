(function () {
  const allowedReactions = new Set(["👍", "❤️", "😂", "👏", "😮", "🎉"]);
  let callStartedAt = null;
  let callTimer = null;

  function formatDuration(milliseconds) {
    const totalSeconds = Math.max(0, Math.floor(milliseconds / 1000));
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;
    return [hours, minutes, seconds].map(value => String(value).padStart(2, "0")).join(":");
  }

  function renderCallDuration() {
    const display = document.getElementById("call-duration");
    if (!display) return;
    display.textContent = callStartedAt === null ? "00:00:00" : formatDuration(Date.now() - callStartedAt);
  }

  window.startCallTimer = function (resetSession) {
    if (resetSession || callStartedAt === null) {
      callStartedAt = Date.now();
    }
    if (callTimer !== null) return;
    renderCallDuration();
    callTimer = setInterval(renderCallDuration, 1000);
  };

  window.stopCallTimer = function () {
    if (callTimer !== null) {
      clearInterval(callTimer);
      callTimer = null;
    }
    callStartedAt = null;
    renderCallDuration();
  };

  window.showReaction = function (participantId, reaction) {
    if (!allowedReactions.has(reaction)) return;
    const tileId = participantId === undefined || participantId === null
      ? "local"
      : String(participantId);
    const tile = tileId === "local"
      ? document.getElementById("local-tile")
      : document.querySelector(`[data-participant-id="${CSS.escape(tileId)}"]`);
    if (!tile) return;

    const reactionNode = document.createElement("div");
    reactionNode.className = "reaction-float";
    reactionNode.setAttribute("aria-hidden", "true");
    reactionNode.textContent = reaction;
    tile.appendChild(reactionNode);
    setTimeout(() => reactionNode.remove(), 3000);
  };

  document.querySelectorAll("[data-reaction]").forEach(button => {
    button.addEventListener("click", () => {
      const reaction = button.dataset.reaction;
      if (!allowedReactions.has(reaction)) return;
      if (typeof send === "function") {
        send({kind: "reaction", reaction});
      }
    });
  });

  window.stopCallTimer();
})();
