// 記事の本文の画像をタップ（クリック）すると、画面いっぱいに拡大して表示する。
// 拡大表示はどこをタップしても閉じる。画像の外（暗くした背景）でも、画像の上でもよい。Esc キーでも閉じる。
// 拡大には Hugo が作った大きめの画像（data-zoom-src、長辺 2400px 以内）を使う。
// 読み込み終わるまでは、本文に表示している画像をそのまま大きく出しておく。

// ページ内のほかのスクリプトと名前がぶつからないよう、全体を関数の中に閉じる。
(() => {
  // 図として置いた画像だけを対象にする。リンクを張った画像はリンクのほうを優先する。
  const images = Array.from(document.querySelectorAll(".post-content figure img"))
    .filter((image) => !image.closest("a"));
  if (images.length === 0 || typeof HTMLDialogElement !== "function") return;

  const dialog = document.createElement("dialog");
  dialog.className = "image-zoom";
  dialog.setAttribute("aria-label", "拡大した画像");
  const zoomed = document.createElement("img");
  dialog.append(zoomed);
  document.body.append(dialog);

  // <dialog> の中も外（::backdrop）も、クリックはすべて dialog 要素に届く。
  dialog.addEventListener("click", () => dialog.close());
  // 拡大用の画像を読み込み中なら、その URL を持つ。
  let pending;
  dialog.addEventListener("close", () => {
    pending = undefined;
    zoomed.removeAttribute("src");
  });

  const open = (image) => {
    zoomed.src = image.currentSrc || image.src;
    zoomed.alt = image.alt;
    dialog.showModal();

    const { zoomSrc } = image.dataset;
    pending = zoomSrc;
    if (!zoomSrc) return;
    const large = new Image();
    large.onload = () => {
      // 読み込み中に閉じたり、別の画像を開き直したりしていたら差し替えない。
      if (pending === zoomSrc) zoomed.src = zoomSrc;
    };
    large.src = zoomSrc;
  };

  images.forEach((image) => {
    image.classList.add("image-zoomable");
    image.tabIndex = 0;
    image.setAttribute("aria-haspopup", "dialog");
    image.addEventListener("click", () => open(image));
    image.addEventListener("keydown", (event) => {
      if (event.key !== "Enter" && event.key !== " ") return;
      event.preventDefault();
      open(image);
    });
  });
})();
