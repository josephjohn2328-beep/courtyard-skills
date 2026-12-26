import type { Address } from "viem";
import { GraduationCap } from "lucide-react";
import { CourtyardSkills7e93Abi, CourtyardSkills7e93Address } from "../contracts";
import { chain, publicClient } from "../lib/chain";
import { G, P, T, gd, none, same, who, type Act, type Ctx, type Product, type View } from "../studio/kit";
import { Track } from "../studio/scenes";

const address = CourtyardSkills7e93Address[chain.id];
const load = (user: Address, at: bigint) => publicClient.readContract({ address: address!, abi: CourtyardSkills7e93Abi, functionName: "look", args: [user, at], authorizationList: undefined });
type Data = Awaited<ReturnType<typeof load>>;
const sample: Data = { time: T, pages: 1n, course: "Fix a phone screen", steps: ["Open it safely", "Take out the old screen", "Fit the new one", "Test every button"], prize: G(250), fund: G(3000), graduates: 6n, me: { who: P(1), name: "Ada", work: "Photo is in the group", step: 2, waiting: true, certificate: 0n },
  learners: [{ who: P(2), name: "Bola", work: "Video of the new screen working", step: 3, waiting: true, certificate: 0n }, { who: P(3), name: "Chidi", work: "", step: 4, waiting: false, certificate: 6n }] };

function view({ d, me, boss }: Ctx<Data>): View {
  const open = Boolean(d.course), joined = !none(d.me.who), step = d.me.step;
  const fund: Act = { label: "Add to the prize fund", done: "Added to the fund", method: "addToFund", fields: [{ key: "amount", label: "Amount (G$)", kind: "gd", hint: "500" }], args: (f) => [f.gd("amount")], spend: (f) => f.gd("amount") };
  return {
    scene: <Track steps={[...(open ? d.steps : ["Step one", "Step two", "Step three", "Step four"]).map((label, i) => ({ label, note: joined && i === step && d.me.waiting ? "With the teacher" : undefined, state: joined && i < step ? "done" as const : joined && i === step ? "now" as const : "next" as const })), { label: "Your certificate", note: d.prize ? "and " + gd(d.prize) : "yours for good", state: step === 4 && joined ? "done" as const : "next" as const }]} />,
    stats: [["Graduates", String(d.graduates)], ["Learning", String(d.learners.filter((l) => l.step < 4).length)], ["Prize fund", gd(d.fund)]],
    title: !open ? (boss ? "Write your course" : "Starting soon") : boss ? d.learners.filter((l) => l.waiting).length + " waiting for you" : !joined ? d.course : step === 4 ? "You did it, " + d.me.name : d.me.waiting ? "The teacher is checking" : "Step " + (step + 1) + ": " + d.steps[step],
    text: !open ? "Name the skill and the four steps to get there." : boss ? "Check each person’s work below. Be fair, it’s their proof." : !joined ? "Join free. Send your work after each step." : step === 4 ? "Certificate number " + d.me.certificate + " is in your wallet for good." : d.me.waiting ? "You can send it again if you want to change something." : "Do it, then send a link or a short note as proof.",
    acts: [!open && boss && { label: "Open the course", done: "Your course is open", method: "openCourse", fields: [{ key: "course", label: "What will they learn?", kind: "text", hint: "Fix a phone screen" }, ...["one", "two", "three", "four"].map((key, i) => ({ key, label: "Step " + (i + 1), kind: "text" as const, hint: ["Open it safely", "Take out the old screen", "Fit the new one", "Test every button"][i] })), { key: "prize", label: "Prize for each graduate", kind: "pick", start: "0", options: [["0", "No prize"], ["100", "100 G$"], ["250", "250 G$"], ["500", "500 G$"]] }],
        args: (f) => [f.text("course"), f.text("one"), f.text("two"), f.text("three"), f.text("four"), f.int("prize") * 10n ** 18n] },
      open && !boss && !joined && { label: "Join the course", done: "You’re in the class", method: "joinCourse", fields: [{ key: "name", label: "Your name", kind: "text", hint: "Ada" }], args: (f) => [f.text("name")] },
      open && joined && step < 4 && { label: d.me.waiting ? "Send it again" : "Send my work", done: "Sent to the teacher", method: "sendWork", fields: [{ key: "work", label: "Link or note", kind: "text", hint: "Photo is in the group" }], args: (f) => [f.text("work")] }, open && fund],
    list: { title: boss ? "Your class" : "The class", empty: "No one has joined yet.", cards: d.learners.map((l) => ({ id: l.who, title: l.name, bar: l.step / 4, tag: l.step === 4 ? "Graduate" : l.waiting ? "Waiting" : "Step " + (l.step + 1), tone: l.step === 4 ? "good" : l.waiting ? "warn" : undefined, note: l.waiting ? "“" + l.work + "”" : who(l.who, me),
      acts: [boss && l.waiting && !same(l.who, me) && { label: "It’s good", done: l.step === 3 ? "Certificate made" : "Step approved", method: "checkWork", args: () => [l.who, true] }, boss && l.waiting && !same(l.who, me) && { label: "Try again", done: "Sent back", method: "checkWork", args: () => [l.who, false] }] })) },
  };
}

export const product: Product<Data> = { address, abi: CourtyardSkills7e93Abi, icon: GraduationCap, load, sample, view,
  layout: [["page",["words","picture","next","extra","scene","stats","list","how"]]],
  how: [
  "The teacher names the course and its four steps.",
  "You join with your name and send your work for each step.",
  "The teacher says it’s good, or asks you to try again.",
  "After step four your certificate is made. It’s an NFT that can’t be sold or moved, so it always means you did it.",
  "Anyone can put G$ in the prize fund. Each graduate gets the prize while it lasts."
] };
