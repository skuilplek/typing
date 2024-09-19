<!DOCTYPE html>
<!-- Coding By CodingNepal - youtube.com/codingnepal -->
<html lang="en" dir="ltr">

<head>
  <meta charset="utf-8">
  <title>Typing Practise</title>
  <link rel="stylesheet" href="/theme/css/style.css?CCTIME">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>

<body>
  <div class="wrapper">
    <div class="heading">
      <h3>HEADING</h3>
    </div>
    <input type="text" class="input-field">
    <div class="content-box">
      <div class="typing-text">
        <p></p>
      </div>
      <div class="content">
        <ul class="result-details">
          <li class="timetaken">
            <p>Time:</p>
            <span><b>0</b>s</span>
          </li>
          <li class="mistake">
            <p>Mistakes:</p>
            <span>0</span>
          </li>
          <li class="wpm">
            <p>WPM:</p>
            <span>0</span>
          </li>
          <li class="accuracy">
            <p>Accuracy:</p>
            <span>100%</span>
          </li>
          <li class="time">
            <p>Time Left:</p>
            <span><b>MAXTIME</b>s</span>
          </li>
        </ul>
        <button class="button">Again</button>
      </div>
    </div>
  </div>
  <div class="home">
    <a class="button" style="padding:7px;" href="/index.php">Home</a>
    <a class="button" style="padding:7px;" href="#!" onclick="toggleKeyboard()">Keyboard</a>
  </div>
  <div class="keyboard " id="keyboard">
    <img src="/theme/img/keyboard.jpg" />
    <button onclick="toggleKeyboard()">x</button>
  </div>
  <!-- <script src="/theme/js/paragraphs.js"></script> -->
  <script>
    const paragraphs = [
      DATA
    ];
  </script>
  <!-- <script src="/theme/js/script.js"></script> -->
  <script>
    const typingText = document.querySelector(".typing-text p"),
      inpField = document.querySelector(".wrapper .input-field"),
      tryAgainBtn = document.querySelector(".content button"),
      timeTag = document.querySelector(".time span b"),
      timeTakenTag = document.querySelector(".timetaken span b"),
      mistakeTag = document.querySelector(".mistake span"),
      wpmTag = document.querySelector(".wpm span"),
      cpmTag = document.querySelector(".cpm span");
    accuracyTag = document.querySelector(".accuracy span");

    let timer,
      maxTime = 120,
      timeLeft = maxTime,
      timeTaken = 0,
      charIndex = mistakes = isTyping = 0,
      currentParagraph = '';

    function countWords(paragraph) {
      // Use a regular expression to split the paragraph into words
      // Words are considered sequences of characters separated by spaces
      var words = paragraph.split(/\s+/);

      // Filter out any empty strings that might result from multiple spaces
      words = words.filter(function (word) {
        return word.length > 0;
      });

      // Return the count of words
      return words.length;
    }

    function loadParagraph() {
      const ranIndex = Math.floor(Math.random() * paragraphs.length);
      typingText.innerHTML = "";
      currentParagraph = paragraphs[ranIndex];
      maxTime = countWords(currentParagraph) * 5;
      timeLeft = maxTime;
      timeTag.innerText = maxTime;
      paragraphs[ranIndex].split("").forEach(char => {
        let span = `<span>${char}</span>`
        typingText.innerHTML += span;
      });
      typingText.querySelectorAll("span")[0].classList.add("active");
      document.addEventListener("keydown", () => inpField.focus());
      typingText.addEventListener("click", () => inpField.focus());
    }

    function initTyping() {
      let characters = typingText.querySelectorAll("span");
      let typedChar = inpField.value.split("")[charIndex];
      if (charIndex < characters.length - 1 && timeLeft > 0) {
        if (!isTyping) {
          timer = setInterval(initTimer, 1000);
          isTyping = true;
        }
        if (typedChar == null) {
          if (charIndex > 0) {
            charIndex--;
            if (characters[charIndex].classList.contains("incorrect")) {
              //mistakes--; //Keep initial mistakes or remove them when they are corrected
            }
            characters[charIndex].classList.remove("correct", "incorrect");
          }
        } else {
          if (characters[charIndex].innerText == typedChar) {
            characters[charIndex].classList.add("correct");
          } else {
            mistakes++;
            characters[charIndex].classList.add("incorrect");
          }
          charIndex++;
        }
        characters.forEach(span => span.classList.remove("active"));
        characters[charIndex].classList.add("active");

        let wpm = Math.round(((charIndex - mistakes) / 5) / (maxTime - timeLeft) * 60);
        wpm = wpm < 0 || !wpm || wpm === Infinity ? 0 : wpm;
        wpmTag.innerText = wpm;
        mistakeTag.innerText = mistakes;
        cpmTag.innerText = charIndex - mistakes;
      } else {
        clearInterval(timer);
        inpField.value = "";
      }
    }

    function accuracy() {
      let totalCharacters = currentParagraph.length;
      let correct = totalCharacters - mistakes;
      // console.log('tot: '+ totalCharacters+', correct: '+correct+', wrong: '+mistakes);

      // let acc = Math.round((correct / totalCharacters) * 100);
      let acc = (correct / totalCharacters) * 100;
      accuracyTag.innerText = acc.toFixed(2) + "%";
    }

    function initTimer() {
      if (timeLeft > 0) {
        timeLeft--;
        timeTaken++;
        timeTag.innerText = timeLeft;
        timeTakenTag.innerText = timeTaken;
        let wpm = Math.round(((charIndex - mistakes) / 5) / (maxTime - timeLeft) * 60);
        wpmTag.innerText = wpm;
        accuracy();
      } else {
        clearInterval(timer);
      }
    }

    function resetGame() {
      loadParagraph();
      clearInterval(timer);
      timeLeft = maxTime;
      timeTaken = 0;
      charIndex = mistakes = isTyping = 0;
      inpField.value = "";
      timeTag.innerText = timeLeft;
      timeTakenTag.innerText = timeTaken;
      wpmTag.innerText = 0;
      mistakeTag.innerText = 0;
      accuracyTag.innerText = '100%';
    }

    function toggleKeyboard() {
      var keyboard = document.getElementById("keyboard");
      keyboard.style.display = (keyboard.style.display === "none") ? "block" : "none";
    }

    loadParagraph();
    inpField.addEventListener("input", initTyping);
    tryAgainBtn.addEventListener("click", resetGame);
  </script>
</body>

</html>