using System;
namespace Atma.Json.Tests
{
	class JsonNumberTests
	{
		private static void ReadNumber<T, K>(T actual, K expected)
			where K : var
		{
			let jr = scope JsonReader();
			let expectedStr = scope $"{expected}";
			Assert.IsTrue(jr.Parse<T>(expectedStr) case .Ok(let val));

			if (typeof(T) == typeof(float))
			{
				var valCopy = val;
				var expectedCopy = expected;
				float v = *(float*)&valCopy;
				float e = *(float*)&expectedCopy;
				let diff = v - e;
				Assert.IsTrue((diff < 0 ? -diff : diff) < 0.0001f);
			}
			else if (typeof(T) == typeof(Nullable<float>))
			{
				var valCopy = val;
				var expectedCopy = expected;
				Nullable<float> v = *(Nullable<float>*)&valCopy;
				Nullable<float> e = *(Nullable<float>*)&expectedCopy;
				if (v.HasValue && e.HasValue)
				{
					let diff = v.Value - e.Value;
					Assert.IsTrue((diff < 0 ? -diff : diff) < 0.0001f);
				}
				else
				{
					Assert.IsTrue(!v.HasValue && !e.HasValue);
				}
			}
			else if (typeof(T) == typeof(double))
			{
				var valCopy = val;
				var expectedCopy = expected;
				double v = *(double*)&valCopy;
				double e = *(double*)&expectedCopy;
				let diff = v - e;
				Assert.IsTrue((diff < 0 ? -diff : diff) < 0.000001);
			}
			else if (typeof(T) == typeof(Nullable<double>))
			{
				var valCopy = val;
				var expectedCopy = expected;
				Nullable<double> v = *(Nullable<double>*)&valCopy;
				Nullable<double> e = *(Nullable<double>*)&expectedCopy;
				if (v.HasValue && e.HasValue)
				{
					let diff = v.Value - e.Value;
					Assert.IsTrue((diff < 0 ? -diff : diff) < 0.000001);
				}
				else
				{
					Assert.IsTrue(!v.HasValue && !e.HasValue);
				}
			}
			else
			{
				Assert.EqualTo((K)val, expected);
			}
		}

		private static void ReadNumber<T>(T expected) => ReadNumber<T, T>(expected, expected);

		[Test]
		public static void ReadNumber()
		{
			for (var i < 1024)
			{
				ReadNumber<uint32>((.)i * 7);
				ReadNumber<int32>((.)i * 7);
				ReadNumber<int32>((.)i * -7);
				ReadNumber<int>((.)i * 7);
				ReadNumber<uint>((.)i * 7);
				ReadNumber<int>((.)i * -7);
			}

			ReadNumber<int>(int.MinValue);
			ReadNumber<int>(int.MaxValue);

			for (var i < 1024)
			{
				ReadNumber<float>(i / 1024);
				ReadNumber<float>(i / -1024);
				ReadNumber<double>(i / 1024);
				ReadNumber<double>(i / -1024);
			}
		}

		private static void WriteNumber<T>(T actual)
		{
			let json = scope String();
			Assert.IsTrue(JsonConvert.Serialize(actual, json));
			Assert.EqualTo(json, scope $"{actual}");
		}

		[Test]
		public static void WriteNumber()
		{
			for (var i < 1024)
			{
				ReadNumber<uint32>((.)i * 7);
				ReadNumber<int32>((.)i * 7);
				ReadNumber<int32>((.)i * -7);
				ReadNumber<int>((.)i * 7);
				ReadNumber<uint>((.)i * 7);
				ReadNumber<int>((.)i * -7);
			}

			ReadNumber<int>(int.MinValue);
			ReadNumber<int>(int.MaxValue);

			for (var i < 1024)
			{
				ReadNumber<float>(i / 1024);
				ReadNumber<float>(i / -1024);
				ReadNumber<double>(i / 1024);
				ReadNumber<double>(i / -1024);
			}
		}

		[Test]
		public static void ReadNullableNumber()
		{
			Assert.IsTrue(JsonConvert.Deserialize<int?>("null") case .Ok(let val));
			Assert.IsFalse(val.HasValue);

			for (var i < 1024)
			{
				ReadNumber<uint32?>((uint32)i * 7);
				ReadNumber<int32?>((int32)i * 7);
				ReadNumber<int32?>((int32)i * -7);
				ReadNumber<int?>((int)i * 7);
				ReadNumber<uint?>((uint)i * 7);
				ReadNumber<int?>((.)i * -7);
			}

			ReadNumber<int?>(int.MinValue);
			ReadNumber<int?>(int.MaxValue);

			for (var i < 1024)
			{
				ReadNumber<float?>((.)i / 1024);
				ReadNumber<float?>((.)i / -1024);
				ReadNumber<double?>(i / 1024);
				ReadNumber<double?>(i / -1024);
			}
		}

		[Test]
		public static void ReadPointerNumber()
		{
			{
				Assert.IsTrue(JsonConvert.Deserialize<int*>("null") case .Ok(let val));
				Assert.IsNull(val);
			}
			{
				Assert.IsTrue(JsonConvert.Deserialize<int*>("1") case .Ok(let val));
				Assert.EqualTo(*val, 1);
				delete val;
			}
		}
	}
}
