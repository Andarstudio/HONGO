const id = Number(new URLSearchParams(location.search).get("id"));
const $ = (x) => document.getElementById(x);

browser.runtime.sendMessage({ type: "get", id }).then((info) => {
  if (!info) { $("name").textContent = "This warning has already been handled."; return; }
  $("name").textContent = info.name;
  info.signals.forEach((s) => {
    const li = document.createElement("li");
    li.textContent = s;
    $("signals").append(li);
  });
});

async function act(type) {
  await browser.runtime.sendMessage({ type, id });
  window.close();
}
$("keep").onclick = () => act("keep");
$("del").onclick = () => act("delete");
