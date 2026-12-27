import { Component } from '@angular/core';
import { Tale } from '../../models/tale.model';

@Component({
  selector: 'app-tales',
  imports: [],
  templateUrl: './tales.html',
  styleUrl: './tales.scss',
})
export class Tales {
  tales: Tale[] = [
    { name: "Goal......", value: "We'll analyze you! I mean the books you're reading :)" },
    { name: "Library...", value: "We currently have 999 books waiting to be read......." },
    { name: "Import.....", value: "Did you know? You can import your own books too......" },
    { name: "Platforms..", value: "{Android} => Get it form the cat....................." },
  ];
}
