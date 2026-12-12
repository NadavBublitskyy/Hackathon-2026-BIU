export const nvidiaBrowserModel = "NVIDIA Nemotron 3 Nano 4B (on device)";
let worker;

export function answerWithNvidia(prompt, snippets, onStatus) {
  worker ??= new Worker(new URL("./nvidiaBrowserWorker.js", import.meta.url), { type: "module" });
  return new Promise((resolve, reject) => {
    worker.onmessage = ({ data }) => {
      if (data.status) {
        onStatus(data.status);
      } else if (data.answer) {
        resolve(data.answer);
      } else {
        worker.terminate();
        worker = undefined;
        reject(new Error(data.error));
      }
    };
    worker.onerror = () => {
      worker.terminate();
      worker = undefined;
      reject(new Error("NVIDIA could not start on this device."));
    };
    worker.postMessage({ prompt, snippets });
  });
}
