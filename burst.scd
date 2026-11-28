//1/2: Run this chunk to load SynthDefs.
(
s.waitForBoot({
	SynthDef.new(\burst, {
		arg freq, pan, amp, out;
		var sig, panEnv, ampEnv, freqEnv;
		ampEnv = EnvGen.ar(Env.new([0, amp, 0], [1, 2], [10, -10]), doneAction:2);
		panEnv = EnvGen.ar(Env.new([pan, 0, pan*(-1)], [1, 2], [10, -10]), doneAction:2);
		freqEnv = EnvGen.ar(Env.new([1.5, 0.8], [3], [-10]), doneAction:2);
		sig = 4.collect({
			arg i;
			LFSaw.ar(freq*freqEnv*(1.01.pow(i)), mul:0.1);
		});
		sig = sig.sum;
		sig = sig * ampEnv;
		sig = Pan2.ar(sig, panEnv);
		Out.ar(out, sig);
	}).add;

	SynthDef.new(\reverb, {
		arg in, out,
		mix, room, damp;
		var inSig, sig;
		inSig = In.ar(in, 2);
		sig = FreeVerb.ar(inSig, mix, room, damp);
		Out.ar(out, sig);
	}).add;
})
)

//2/2: Run this chunk for sound.
(
~reverbBus = Bus.audio(s, 2);

Synth(\reverb, [\in, ~reverbBus, \out, 0, \mix, 1, \room, 1, \damp, 1]);
Synth(\burst, [\freq, 1800, \pan, 1, \amp, 5, \out, ~reverbBus]);
)