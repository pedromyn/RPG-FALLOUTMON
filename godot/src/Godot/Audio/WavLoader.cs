using Godot;

namespace Falloutmon.Godot.Audio;

/// <summary>Loads WAV streams from res:// with a disk-parse fallback when Godot has not imported them yet.</summary>
public static class WavLoader
{
    public static AudioStream? Load(string resPath, bool loop)
    {
        if (!GodotRuntime.IsAvailable) return null;
        try
        {
            if (ResourceLoader.Exists(resPath))
            {
                var loaded = ResourceLoader.Load<AudioStream>(resPath);
                if (loaded is not null)
                {
                    ApplyLoop(loaded, loop);
                    return loaded;
                }
            }
        }
        catch
        {
            // Fall through to a raw WAV parse.
        }

        try
        {
            if (!global::Godot.FileAccess.FileExists(resPath)) return null;
            var bytes = global::Godot.FileAccess.GetFileAsBytes(resPath);
            return ParsePcm16(bytes, loop);
        }
        catch
        {
            return null;
        }
    }

    public static AudioStreamWav? ParsePcm16(byte[] bytes, bool loop)
    {
        if (bytes.Length < 44) return null;
        if (bytes[0] != (byte)'R' || bytes[1] != (byte)'I' || bytes[2] != (byte)'F' || bytes[3] != (byte)'F')
            return null;
        if (bytes[8] != (byte)'W' || bytes[9] != (byte)'A' || bytes[10] != (byte)'V' || bytes[11] != (byte)'E')
            return null;

        var offset = 12;
        short channels = 1;
        int sampleRate = 22050;
        short bits = 16;
        byte[]? data = null;

        while (offset + 8 <= bytes.Length)
        {
            var chunkId = System.Text.Encoding.ASCII.GetString(bytes, offset, 4);
            var chunkSize = BitConverter.ToInt32(bytes, offset + 4);
            var dataStart = offset + 8;
            if (chunkSize < 0 || dataStart + chunkSize > bytes.Length) break;

            if (chunkId == "fmt ")
            {
                var format = BitConverter.ToInt16(bytes, dataStart);
                channels = BitConverter.ToInt16(bytes, dataStart + 2);
                sampleRate = BitConverter.ToInt32(bytes, dataStart + 4);
                bits = BitConverter.ToInt16(bytes, dataStart + 14);
                if (format != 1 || bits != 16) return null;
            }
            else if (chunkId == "data")
            {
                data = new byte[chunkSize];
                Buffer.BlockCopy(bytes, dataStart, data, 0, chunkSize);
            }

            offset = dataStart + chunkSize + (chunkSize & 1);
        }

        if (data is null || data.Length == 0) return null;

        var stream = new AudioStreamWav
        {
            Data = data,
            Format = AudioStreamWav.FormatEnum.Format16Bits,
            MixRate = sampleRate,
            Stereo = channels > 1,
        };
        ApplyLoop(stream, loop);
        return stream;
    }

    static void ApplyLoop(AudioStream stream, bool loop)
    {
        if (!loop || stream is not AudioStreamWav wav) return;
        wav.LoopMode = AudioStreamWav.LoopModeEnum.Forward;
        wav.LoopBegin = 0;
        var frames = wav.Data.Length / (wav.Stereo ? 4 : 2);
        wav.LoopEnd = Math.Max(0, frames);
    }
}
