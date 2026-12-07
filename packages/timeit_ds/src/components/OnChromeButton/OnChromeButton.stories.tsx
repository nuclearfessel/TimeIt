import type { Meta, StoryObj } from '@storybook/react-vite';
import { OnChromeButton } from './OnChromeButton';

const meta = {
  title: 'Components/OnChromeButton',
  component: OnChromeButton,
  tags: ['autodocs'],
} satisfies Meta<typeof OnChromeButton>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
